# How `temperature` and `top_p` Affect AI Responses

Large language models generate text one token at a time. At each step the model
produces a probability distribution over all possible next tokens, and
`temperature` and `top_p` are two independent sampling controls that decide how
that distribution is turned into an actual choice. They are the main levers for
trading off *determinism and factual consistency* against *diversity and
creativity*.

**Temperature** rescales the probability distribution before a token is sampled.
A low temperature (e.g. `0`–`0.2`) sharpens the distribution so the highest
probability tokens dominate, making responses deterministic, focused and
repeatable — ideal for factual retrieval, classification, or the
knowledge-base answers in this project where we want grounded, consistent
output. A high temperature (e.g. `0.8`–`1.0`) flattens the distribution, giving
lower probability tokens a realistic chance of being chosen; this yields more
varied, creative, and surprising text, at the cost of a higher risk of
wandering off-topic or hallucinating. In the `valid_prompt` classifier we set
`temperature = 0` precisely because we want a stable, single-category answer
every time.

**Top_p** (nucleus sampling) controls *which* tokens are even eligible to be
sampled. Instead of touching the shape of the distribution, it keeps only the
smallest set of most-probable tokens whose cumulative probability reaches `p`,
and discards the long tail. A low `top_p` (e.g. `0.1`) restricts the model to a
tiny pool of very likely tokens — conservative and safe — while a high `top_p`
(e.g. `0.9`–`1.0`) admits a much wider vocabulary and allows more diverse
phrasing. In practice `temperature` and `top_p` are usually tuned *together*:
lowering both produces the most deterministic, on-rails behaviour, while raising
both produces the most open-ended, creative behaviour. A common recommendation
is to adjust one at a time rather than pushing both to extremes, so that the
effect on output quality stays predictable.
