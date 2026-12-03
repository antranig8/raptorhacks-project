import os


# The router tests replace provider calls and do not require a developer's .env.
os.environ.setdefault("SUPABASE_URL", "http://127.0.0.1:54321")
os.environ.setdefault("SUPABASE_KEY", "test-only-supabase-key")
os.environ.setdefault("GROQ_API_KEY", "test-only-groq-key")
