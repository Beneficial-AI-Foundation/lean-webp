"""Measure four public decoders and independently restart triplets for the texture repeat."""
import contextlib
import datetime
import itertools
import json
import os
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path.cwd() / 'bench'))
import run

SEED = 20261124
REPEAT_SEED = 79302
PUBLIC = ['w9', 'w10', 'w10b']
TRIPLES = list(itertools.permutations(PUBLIC))
IMAGES = [Path(i['file']).stem for i in json.loads(run.MANIFEST.read_text())['images']
          if i['expected'] == 'decoded' and i['split'] == 'dev']


def utc():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


@contextlib.contextmanager
def workers(engines, images, paths):
    with contextlib.ExitStack() as stack:
        active = {}
        for engine in engines:
            run.RUNNER = paths[engine]
            for image in images:
                worker = run.Worker(stack, 'head', f'bench/corpus/{image}.webp')
                worker.measured()
                active[engine, image] = worker
        yield active
        for worker in active.values():
            worker.p.stdin.close()
            if worker.p.wait():
                raise RuntimeError(f'worker exited with {worker.p.returncode}')


def measure(log, active, order, image, rnd, session, singles=False):
    for pos, engine in enumerate(order):
        worker = active[engine, image]
        row = worker.batch(1) if singles else worker.measured()
        log.write(json.dumps(dict(session=session, round=rnd, image=image, engine=engine,
                                  order=pos, load1=os.getloadavg()[0], **row)) + '\n')


def mixed(folder, paths):
    rng = random.Random(SEED)
    # Williams design balances position and first-order carryover over each four rounds.
    engines = list(paths)
    label = {image: rng.sample(engines, len(engines)) for image in IMAGES}
    pattern = [0, 1, 3, 2]
    with workers(engines, IMAGES, paths) as active, (folder/'mixed.jsonl').open('w') as log:
        for rnd in range(24):
            for image in rng.sample(IMAGES, len(IMAGES)):
                order = [label[image][(i+rnd)%4] for i in pattern]
                measure(log, active, order, image, rnd, 0)
            log.flush()
        names = ['dev-texture','dev-sprite','dev-large','dev-tiled','dev-icon','dev-narrow']
        with (folder/'latency.jsonl').open('w') as timings:
            for rnd in range(60):
                for image in rng.sample(names, len(names)):
                    order = TRIPLES[(rnd + names.index(image)) % 6]
                    measure(timings, active, order, image, rnd, 0, singles=True)


def texture(folder, paths):
    rng = random.Random(REPEAT_SEED)
    with (folder/'texture.jsonl').open('w') as log:
        for session in range(12):
            startup = TRIPLES[session % 6]
            orders = rng.sample(TRIPLES, len(TRIPLES))
            with workers(startup, ['dev-texture'], paths) as active:
                for rnd, order in enumerate(orders):
                    measure(log, active, order, 'dev-texture', rnd, session)
            log.flush()


def main():
    paths = dict(zip([*PUBLIC, 'route'], map(Path, sys.argv[1:5]), strict=True))
    folder = Path(sys.argv[5])
    folder.mkdir(exist_ok=False)
    os.sched_setaffinity(0, {7})
    start = utc()
    mixed(folder, paths)
    repeat_start = utc()
    texture(folder, paths)
    run.write(folder/'meta.json', dict(start_utc=start, repeat_start_utc=repeat_start, end_utc=utc(),
              hashes={k:run.sha(v) for k,v in paths.items()}, core=7, mixed_seed=SEED, mixed_rounds=24,
              texture_seed=REPEAT_SEED, texture_sessions=12, rounds_per_session=6, individual_rounds=60))


if __name__ == '__main__':
    main()
