"""Compare W22 to W21 in balanced rounds, then repeat each image in fresh processes."""
import contextlib
import datetime
import json
import os
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path.cwd() / 'bench'))
import run

SEED = 79322
REPEAT_SEED = 13922
PUBLIC = ['w21', 'w22']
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
    first = {image: rng.randrange(2) for image in IMAGES}
    with workers(PUBLIC, IMAGES, paths) as active, (folder/'mixed.jsonl').open('w') as log:
        for rnd in range(24):
            for image in rng.sample(IMAGES, len(IMAGES)):
                order = PUBLIC if (rnd + first[image]) % 2 == 0 else PUBLIC[::-1]
                measure(log, active, order, image, rnd, 0)
            log.flush()
        with (folder/'latency.jsonl').open('w') as timings:
            for rnd in range(60):
                for image in rng.sample(IMAGES, len(IMAGES)):
                    order = PUBLIC if (rnd + first[image]) % 2 == 0 else PUBLIC[::-1]
                    measure(timings, active, order, image, rnd, 0, singles=True)


def repeat(folder, paths):
    rng = random.Random(REPEAT_SEED)
    with (folder/'repeat.jsonl').open('w') as log, (folder/'tail.jsonl').open('w') as tail:
        for session in range(8):
            for image in rng.sample(IMAGES, len(IMAGES)):
                startup = PUBLIC if (session + IMAGES.index(image)) % 2 == 0 else PUBLIC[::-1]
                flip = rng.randrange(2)
                with workers(startup, [image], paths) as active:
                    for rnd in range(4):
                        order = PUBLIC if (rnd+flip)%2 == 0 else PUBLIC[::-1]
                        measure(log, active, order, image, rnd, session)
                    if image in ('dev-icon','dev-narrow'):
                        for rnd in range(121):
                            order = PUBLIC if (rnd+flip)%2==0 else PUBLIC[::-1]
                            measure(tail, active, order, image, rnd, session, singles=True)
            log.flush()


def main():
    paths = dict(zip(PUBLIC, map(Path, sys.argv[1:3]), strict=True))
    folder = Path(sys.argv[3])
    folder.mkdir(exist_ok=False)
    os.sched_setaffinity(0, {7})
    start = utc()
    mixed(folder, paths)
    repeat_start = utc()
    repeat(folder, paths)
    run.write(folder/'meta.json', dict(start_utc=start, repeat_start_utc=repeat_start, end_utc=utc(),
              hashes={k:run.sha(v) for k,v in paths.items()}, core=7, mixed_seed=SEED, mixed_rounds=24,
              repeat_seed=REPEAT_SEED, independent_sessions=8, rounds_per_session=4, individual_rounds=60))


if __name__ == '__main__':
    main()
