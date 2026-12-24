"""Build a standalone offline viewer from one or more execution logs."""
import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("logs", nargs="+", type=Path)
parser.add_argument("-o", "--output", required=True, type=Path)
args = parser.parse_args()
datasets = [{"name": p.stem, **json.loads(p.read_text())} for p in args.logs]
payload = json.dumps(datasets, ensure_ascii=False).replace("<", "\\u003c")
template = Path(__file__).with_name("viewer.html").read_text()
args.output.write_text(template.replace("/*TRACE_DATA*/null", payload))
