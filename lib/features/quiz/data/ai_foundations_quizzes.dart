import '../domain/models/quiz_models.dart';

/// Foundational AI developer quizzes: LLM inference and prompt engineering.
const List<Quiz> aiFoundationsQuizzes = <Quiz>[
  Quiz(
    id: 'llm-fundamentals',
    title: 'LLM Fundamentals & Inference',
    subtitle: 'Tokenization, attention, sampling parameters, and KV caching.',
    category: 'Foundation Models',
    difficulty: QuizDifficulty.beginner,
    estimatedMinutes: 4,
    questions: <QuizQuestion>[
      QuizQuestion(
        id: 'llm-q1',
        prompt:
            'What is the primary purpose of the KV cache during autoregressive LLM decoding?',
        options: <String>[
          'Avoid recomputing key and value projections for previously generated tokens',
          'Compress model weights from FP16 to INT4 at runtime',
          'Store user session prompts across separate API requests',
          'Prevent the tokenizer from splitting subword boundaries',
        ],
        correctIndex: 0,
        explanation:
            'Caching past keys and values lets each decoding step attend to prior tokens without recomputing their projections.',
      ),
      QuizQuestion(
        id: 'llm-q2',
        prompt:
            'Lowering `temperature` toward 0 during text generation generally causes the output to:',
        options: <String>[
          'Become more deterministic and favor highest-probability tokens',
          'Use fewer input tokens in the context window',
          'Increase vocabulary size dynamically per step',
          'Disable positional encodings in self-attention',
        ],
        correctIndex: 0,
        explanation:
            'Lower temperature sharpens the softmax probability distribution, concentrating mass on the top-ranked tokens.',
      ),
      QuizQuestion(
        id: 'llm-q3',
        prompt:
            'How does nucleus sampling (`top_p = 0.9`) choose candidate tokens at each step?',
        options: <String>[
          'Selects the smallest set of top-ranked tokens whose cumulative probability reaches 0.9',
          'Always keeps exactly 90 tokens regardless of probability',
          'Samples uniformly from all tokens with probability below 0.9',
          'Discards the top 10% most probable tokens to boost creativity',
        ],
        correctIndex: 0,
        explanation:
            'Top-p dynamically adjusts the candidate pool size based on the cumulative probability mass threshold.',
      ),
      QuizQuestion(
        id: 'llm-q4',
        prompt:
            'Why do LLMs process text as subword tokens (e.g., BPE) rather than whole words or raw characters?',
        options: <String>[
          'Balances vocabulary size with sequence length and handles rare or unseen words gracefully',
          'Eliminates the need for positional embeddings',
          'Guarantees every word maps to a single integer ID',
          'Allows models to skip softmax normalization',
        ],
        correctIndex: 0,
        explanation:
            'Subword tokenization keeps vocabularies compact while avoiding out-of-vocabulary failures and overly long character sequences.',
      ),
      QuizQuestion(
        id: 'llm-q5',
        prompt:
            'What causes quadratic memory/compute scaling in standard dense self-attention with sequence length N?',
        options: <String>[
          'Every token attends to every other token, producing an N x N attention score matrix per head',
          'The tokenizer re-reads the entire vocabulary N times per layer',
          'LayerNorm parameters grow proportionally to N^2',
          'Output logits multiply vocabulary size by N^2 at every step',
        ],
        correctIndex: 0,
        explanation:
            'Computing pairwise query-key dot products across all N positions yields O(N^2) attention scores unless sparse/linear attention is used.',
      ),
    ],
  ),
  Quiz(
    id: 'prompt-structured-outputs',
    title: 'Prompting & Structured Outputs',
    subtitle: 'Few-shot design, JSON schemas, tool schemas, and safety.',
    category: 'Prompt Engineering',
    difficulty: QuizDifficulty.beginner,
    estimatedMinutes: 4,
    questions: <QuizQuestion>[
      QuizQuestion(
        id: 'prompt-q1',
        prompt:
            'What is the most reliable way to enforce a strict JSON response shape in production?',
        options: <String>[
          'Use native structured outputs / JSON Schema constrained decoding alongside validation',
          'Add "please only output valid JSON" in uppercase at the end of the prompt',
          'Set temperature to 1.5 and retry until jsonDecode succeeds',
          'Strip all whitespace from the system prompt',
        ],
        correctIndex: 0,
        explanation:
            'Schema-constrained decoding or tool-call schemas enforce structural validity at token generation time.',
      ),
      QuizQuestion(
        id: 'prompt-q2',
        prompt:
            'Which defense best mitigates indirect prompt injection inside retrieved external documents?',
        options: <String>[
          'Treat retrieved text as untrusted data, delimit contexts clearly, and enforce least-privilege tool policies',
          'Ask the model politely in the user message to ignore malicious text',
          'Increase max output tokens so instructions get truncated',
          'Convert retrieved text to all lowercase before sending',
        ],
        correctIndex: 0,
        explanation:
            'Prompt boundaries alone are porous; privilege separation, strict tool permissions, and confirmation gates limit impact.',
      ),
      QuizQuestion(
        id: 'prompt-q3',
        prompt:
            'When is few-shot prompting most effective compared to zero-shot instructions?',
        options: <String>[
          'When demonstrating exact formatting, edge-case classification boundaries, or domain style',
          'When you want to permanently update the base model weights',
          'When reducing input prompt token count to zero',
          'When bypassing model context window limits',
        ],
        correctIndex: 0,
        explanation:
            'In-context examples clarify nuanced patterns and output conventions much better than prose rules alone.',
      ),
      QuizQuestion(
        id: 'prompt-q4',
        prompt:
            'Why should developer/system instructions stay separated from raw end-user input?',
        options: <String>[
          'Preserves instruction hierarchy so user text is less likely to override core behavioral rules',
          'Allows the client app to skip UTF-8 encoding',
          'Halves the latency of embedding models',
          'Prevents JSON parsing errors in Dart',
        ],
        correctIndex: 0,
        explanation:
            'Modern models are trained to respect role hierarchy, prioritizing system/developer directives over user content.',
      ),
      QuizQuestion(
        id: 'prompt-q5',
        prompt:
            'Why can asking a model to output reasoning fields before the final classification improve accuracy?',
        options: <String>[
          'Intermediate tokens provide working memory so the final token attends over explicit analysis',
          'It reduces output token usage to zero',
          'It permanently caches weights in shared preferences',
          'It disables sampling temperature for the entire session',
        ],
        correctIndex: 0,
        explanation:
            'Generating structured rationale before the label lets later autoregressive steps condition on explicit intermediate cues.',
      ),
    ],
  ),
];
