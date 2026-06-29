install:
	pip install -r requirements.txt

run:
	python scripts/run_all.py

test:
	pytest -q
