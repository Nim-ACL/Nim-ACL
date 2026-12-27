#!/usr/bin/env python3
"""Prepare a source-sidecar experiment, then exec the local AHC evaluator."""
import argparse
import json
import os
from pathlib import Path
import signal
import sys

from tune import dump, run_command


def prepare(source, sidecar, result, resume):
    source, sidecar, result = (p.resolve() for p in (source, sidecar, result))
    if source.suffix != '.nim' or not source.is_file():
        raise ValueError('expected a saved Nim source')
    setup = result.with_name(result.name + '.setup')
    effective = setup / 'effective.json'
    if resume:
        if not effective.is_file() or not (result / 'metadata.json').is_file():
            raise ValueError('no initialized experiment to resume')
        return effective
    if result.exists(): raise ValueError('result directory already exists')
    setup.mkdir(parents=True, exist_ok=False)
    config = json.loads(sidecar.read_text())
    binary = setup / 'solver'
    values = {'{source}': str(source), '{binary}': str(binary), '{cache}': str(setup/'nimcache')}
    def expand(argv):
        result = []
        for arg in argv:
            for key, value in values.items():
                arg = arg.replace(key, value)
            result.append(arg)
        return result
    if 'build' in config:
        command = expand(config['build'])
        empty = setup / 'empty'; empty.write_bytes(b'')
        result_info = run_command(command, sidecar.parent, empty, setup/'build.stdout', setup/'build.stderr', os.environ.copy(), config.get('build_timeout',120))
        dump(setup/'build-result.json', result_info)
        if result_info['status'] != 'ok' or not binary.is_file():
            raise ValueError('build failed; see ' + str(setup/'build.stderr'))
    config['solver'] = expand(config['solver'])
    if 'scorer' in config: config['scorer'] = expand(config['scorer'])
    for phase in ('train','selection','holdout'):
        if phase in config:
            config[phase]['inputs'] = [str((sidecar.parent / p).resolve()) for p in config[phase]['inputs']]
    config['artifacts'] = [str((sidecar.parent/p).resolve()) for p in config.get('artifacts', [])] + [str(source),str(sidecar)]
    dump(effective, config)
    return effective


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=['batch','run'])
    parser.add_argument('source', type=Path)
    parser.add_argument('sidecar', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--resume', action='store_true')
    args=parser.parse_args()
    def stop(signum, frame): raise KeyboardInterrupt
    signal.signal(signal.SIGTERM, stop)
    effective=prepare(args.source,args.sidecar,args.output,args.resume)
    command=[sys.executable,str(Path(__file__).resolve().with_name('tune.py')),args.mode,str(effective),str(args.output.resolve())]
    if args.resume:command.append('--resume')
    os.execv(sys.executable,command)


if __name__=='__main__': main()
