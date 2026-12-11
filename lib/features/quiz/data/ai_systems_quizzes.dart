import '../domain/models/quiz_models.dart';

/// Applied AI systems quizzes: RAG retrieval pipelines and agent evaluations.
const List<Quiz> aiSystemsQuizzes = <Quiz>[
  Quiz(
    id: 'rag-vector-search',
    title: 'RAG, Embeddings & Retrieval',
    subtitle: 'Chunking strategies, hybrid search, reranking, and grounding.',
    category: 'Retrieval Systems',
    difficulty: QuizDifficulty.intermediate,
    estimatedMinutes: 5,
    questions: <QuizQuestion>[
      QuizQuestion(
        id: 'rag-q1',
        prompt:
            'Why do production RAG pipelines often combine dense vector search with BM25 lexical search?',
        options: <String>[
          'Dense embeddings capture semantics while BM25 excels at exact identifiers, error codes, and rare terms',
          'BM25 automatically translates queries into vector embeddings',
          'Combining them removes the need to chunk documents',
          'Vector databases cannot store metadata filters on their own',
        ],
        correctIndex: 0,
        explanation:
            'Hybrid retrieval pairs semantic similarity with exact keyword matching, improving recall on technical queries.',
      ),
      QuizQuestion(
        id: 'rag-q2',
        prompt:
            'What role does a cross-encoder reranker play in a two-stage retrieval pipeline?',
        options: <String>[
          'Jointly scores query-document pairs on top-K candidates for higher precision before LLM generation',
          'Splits PDFs into fixed-size 50-character strings during ingestion',
          'Replaces the LLM generator entirely during inference',
          'Compresses 1536-dim embeddings into 1-bit integers only for storage',
        ],
        correctIndex: 0,
        explanation:
            'Cross-encoders are too slow over millions of docs, but ideal for accurately re-ordering the top 20–100 retrieved candidates.',
      ),
      QuizQuestion(
        id: 'rag-q3',
        prompt:
            'What is a common pitfall of making RAG document chunks either far too small or far too large?',
        options: <String>[
          'Too small loses surrounding context; too large dilutes embedding specificity and crowds the prompt',
          'Small chunks double the embedding vector dimensionality',
          'Large chunks cannot be stored in UTF-8 databases',
          'Chunk size has no effect on retrieval quality',
        ],
        correctIndex: 0,
        explanation:
            'Chunking balances focused semantic representation with enough local context for accurate synthesis.',
      ),
      QuizQuestion(
        id: 'rag-q4',
        prompt:
            'Which metric directly evaluates whether a RAG answer is supported by the retrieved context rather than fabricated?',
        options: <String>[
          'Faithfulness / groundedness',
          'Requests per second (RPS)',
          'Embedding dimension count',
          'Cosine norm of the system prompt',
        ],
        correctIndex: 0,
        explanation:
            'Faithfulness checks that claims in the generated response are entailed by the retrieved source passages.',
      ),
      QuizQuestion(
        id: 'rag-q5',
        prompt:
            'Why should query embeddings and document embeddings always come from the same (or aligned) embedding model version?',
        options: <String>[
          'Vectors from different models live in incompatible semantic spaces, breaking similarity comparisons',
          'Different models produce incompatible UTF-8 strings',
          'Vector databases reject queries from newer SDK versions',
          'It automatically doubles the context window size',
        ],
        correctIndex: 0,
        explanation:
            'Cosine similarity is only meaningful when query and document vectors share the same learned coordinate space.',
      ),
    ],
  ),
  Quiz(
    id: 'ai-agents-evals',
    title: 'AI Agents, Tools & Evals',
    subtitle: 'Tool-calling loops, state management, guardrails, and evaluation.',
    category: 'Agent Engineering',
    difficulty: QuizDifficulty.advanced,
    estimatedMinutes: 5,
    questions: <QuizQuestion>[
      QuizQuestion(
        id: 'agent-q1',
        prompt:
            'Why should an agent loop enforce an explicit maximum step/iteration budget?',
        options: <String>[
          'Prevents infinite tool-retry loops, runaway token costs, and unbounded latency',
          'Forces the model to skip tool schema validation',
          'Allows parallel subagents to share mutable state unsafely',
          'Eliminates the need for error handling in tool implementations',
        ],
        correctIndex: 0,
        explanation:
            'Bounded iteration budgets provide deterministic termination and cost control when an agent gets stuck.',
      ),
      QuizQuestion(
        id: 'agent-q2',
        prompt:
            'What makes a tool description and parameter schema effective for an LLM agent?',
        options: <String>[
          'Clear purpose, unambiguous parameter constraints, and explicit descriptions of failure or edge cases',
          'Omitted parameter types so the model can guess freely',
          'Packing ten unrelated side effects into a single generic endpoint',
          'Returning raw HTML stack traces on validation errors',
        ],
        correctIndex: 0,
        explanation:
            'Well-scoped tools with crisp schemas and actionable error messages dramatically reduce invalid tool calls.',
      ),
      QuizQuestion(
        id: 'agent-q3',
        prompt:
            'When using an LLM-as-a-judge in automated evals, what improves reliability?',
        options: <String>[
          'Use a clear rubric, calibrated reference examples, and check correlation against human labels',
          'Ask for a single 1–100 score without criteria',
          'Evaluate only on the training prompt itself',
          'Randomize ground-truth answers before scoring',
        ],
        correctIndex: 0,
        explanation:
            'Structured rubrics and human-calibrated benchmarks reduce judge bias and variance.',
      ),
      QuizQuestion(
        id: 'agent-q4',
        prompt:
            'How should destructive or irreversible agent actions (e.g., deleting production data) be gated?',
        options: <String>[
          'Require deterministic policy checks and explicit human-in-the-loop confirmation outside the prompt',
          'Trust the model if temperature is set to 0',
          'Run them silently without logging',
          'Ask the model to double-check itself in a single turn',
        ],
        correctIndex: 0,
        explanation:
            'Enforcing confirmation and authorization at the application/tool boundary ensures safety regardless of prompt output.',
      ),
      QuizQuestion(
        id: 'agent-q5',
        prompt:
            'Why is returning structured, actionable error messages from a failed tool call preferable to generic 500 strings?',
        options: <String>[
          'Allows the agent to self-correct invalid arguments or choose an alternative tool on the next step',
          'Forces the agent to terminate without logging',
          'Automatically increases API rate limits',
          'Removes the need for unit tests on tool wrappers',
        ],
        correctIndex: 0,
        explanation:
            'Clear tool feedback (e.g., missing required field or invalid date format) lets the model recover gracefully in the next iteration.',
      ),
    ],
  ),
];
