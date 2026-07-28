# workflow
- Plan and track work using structured phases ("Faz" / Phase) with explicit todo lists and completion criteria. Confidence: 0.9
- Diagnose bugs with evidence-based root cause analysis (logs, network traces, curl tests) before writing fixes. Confidence: 0.95
- Before fixing AI-related bugs, first verify the actual data flowing through each layer (extracted text length, truncation points, what the LLM actually received) to distinguish whether the problem is in data preparation, prompt design, or the model itself. Confidence: 0.85
- Run regression tests (backend RSpec + frontend build) after every batch of changes. Confidence: 0.85
- Validate AI behavior with real API calls, not just mocked tests — mocks verify code doesn't crash, real calls verify AI produces correct output. Confidence: 0.85
- Evaluate AI output quality using structured categories (success/partial/failure; no-hallucination/hallucination-detected) rather than binary pass/fail. Confidence: 0.8
