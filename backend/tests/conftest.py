from __future__ import annotations

import os

# Settings() is evaluated on first import of app.config — provide a stable test DSN.
os.environ.setdefault("DATABASE_URL", "postgresql+psycopg2://localhost:5432/tradelens_test")
