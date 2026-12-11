-- Prepares the Aurora PostgreSQL database for use as a Bedrock Knowledge Base
-- vector store. Run these statements in the RDS Query Editor (or via the RDS
-- Data API) against the application database created in stack1.

-- 1. Enable the pgvector extension for vector similarity search.
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. Create a dedicated schema that the Knowledge Base will use.
CREATE SCHEMA IF NOT EXISTS bedrock_integration;

-- 3. Create a login role for the Knowledge Base (idempotent).
DO $$
BEGIN
  CREATE ROLE bedrock_user LOGIN;
EXCEPTION WHEN duplicate_object THEN
  RAISE NOTICE 'Role already exists';
END
$$;

-- 4. Give that role full access to the schema.
GRANT ALL ON SCHEMA bedrock_integration TO bedrock_user;

-- 5. Run the remaining statements as bedrock_user so it owns the objects.
SET SESSION AUTHORIZATION bedrock_user;

-- 6. Table that stores the embeddings, the source text chunks and metadata.
--    vector(1536) matches the Amazon Titan Text Embeddings V1 model used by the KB.
CREATE TABLE IF NOT EXISTS bedrock_integration.bedrock_kb (
    id uuid PRIMARY KEY,
    embedding vector(1536),
    chunks text,
    metadata json
);

-- 7. HNSW index for fast cosine-similarity search over the embeddings.
CREATE INDEX IF NOT EXISTS bedrock_kb_embedding_idx
    ON bedrock_integration.bedrock_kb
    USING hnsw (embedding vector_cosine_ops);

-- 8. GIN full-text index on the text chunks. Bedrock requires this index on
--    the text column for hybrid search; without it CreateKnowledgeBase fails.
CREATE INDEX IF NOT EXISTS bedrock_kb_chunks_fts_idx
    ON bedrock_integration.bedrock_kb
    USING gin (to_tsvector('simple', chunks));
