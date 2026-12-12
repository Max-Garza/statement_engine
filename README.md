# billing-rules

Business rule engine for patient billing. Streamlit UI, Python, DuckDB as the local
warehouse. All data is synthetic; controls mimic a PHI (HIPAA) system.

## Setup

Requires [uv](https://docs.astral.sh/uv/) (it installs the pinned Python 3.12).

    uv sync

## Test and check

    uv run pytest
    uv run ruff check .
    uv run ruff format --check .
    uv run mypy src

## Contributing

Changes go through pull requests only; see [docs/change-control.md](docs/change-control.md).
Planned work lives in `openspec/`.
