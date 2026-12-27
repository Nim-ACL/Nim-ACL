import json
import math
from pathlib import Path
import sys
import tempfile
import unittest
from decimal import Decimal

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools/ahc'))
from comparison import rank_training, paired_summary, distribution, difference
from trace_analysis import trace_summary, profile_summary, temperature_estimate, rate_per_second
from tune import experiment, validate, run_one


class AhcTools(unittest.TestCase):
    def test_rank_and_exact_scores(self):
        params = [{}, {}, {}]
        blocks = [('a', None, '', 1), ('b', None, '', 1)]
        rows = []
        for block, scores in [('a', [2**60, 2**60-1, 0]), ('b', [-10, -9, -100])]:
            for i, score in enumerate(scores):
                rows.append(dict(block=block, config=i, score=str(score), status='exit_error' if i == 2 and block == 'a' else 'ok', wall_seconds=1))
        ranks, excluded = rank_training(rows, params, blocks, 'minimize')
        self.assertEqual(excluded, [2]); self.assertEqual([x['mean_rank'] for x in ranks], ['0.5','0.5'])
        pairs = paired_summary([r for r in rows if r['config'] < 2], 1, 'minimize')
        self.assertEqual((pairs['wins'],pairs['losses']), (1,1))
        self.assertEqual(pairs['pairs'][0]['gain'], '1')
        self.assertEqual(difference(Decimal('100000000000000000000000000001'), Decimal('100000000000000000000000000000')), Decimal(1))
        self.assertEqual(distribution([Decimal(-5),Decimal(0),Decimal(5)])['median'],'0')
        self.assertIsNone(paired_summary([dict(block='a',config=0,status='ok',score='0',wall_seconds=1),dict(block='a',config=1,status='ok',score='-1',wall_seconds=1)],1,'minimize')['pairs'][0]['relative_gain'])

    def test_rate_range(self):
        self.assertAlmostEqual(rate_per_second(1e300, 1e300), 1e9)
        self.assertIsNone(rate_per_second(1e300, 1e-300))
        self.assertIsNone(rate_per_second(1.0, 0.0))

    def test_temperature(self):
        self.assertAlmostEqual(temperature_estimate([10.0]*4, .5), 10/math.log(2), places=9)
        losses=[1.0,10.0,100.0]
        t=temperature_estimate(losses,.25)
        self.assertAlmostEqual(sum(math.exp(-d/t) for d in losses)/3,.25, places=10)
        with self.assertRaises(ValueError): temperature_estimate([0.0],.5)

    def test_trace_missing_coverage(self):
        counts=dict(proposals=2,accepted=1,improved=1,worsened=1,acceptedWorse=0,bestUpdates=1,gainSamples=1,acceptedGain=5,gainOverflow=False)
        sample=dict(step=2,elapsedMs=1,neighborhoods={'x':counts})
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp)/'trace.json';p.write_text(json.dumps(dict(events=[dict(kind='anneal/sample',after=json.dumps(sample))],limitReached=True,omitted=4)))
            row=trace_summary(p);self.assertTrue(row['limit_reached']);self.assertIsNone(row['neighborhoods'][0]['net_gain_per_proposal'])

    def test_batch_search_and_resume(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp);script=root/'solver.py';script.write_text('import sys\nprint(int(sys.stdin.read()) + int(sys.argv[1]) + int(sys.argv[2]))\n')
            for i in range(3): (root/f'{i}.in').write_text(str(i))
            config=dict(direction='maximize',solver=[sys.executable,str(script),'{seed}','{param.x}'],score_regex=r'^(\d+)$',baseline={'x':0},grid={'x':[0,1,2]},train={'inputs':['0.in'],'seeds':[1,2]},selection={'inputs':['1.in'],'seeds':[3]},holdout={'inputs':['2.in'],'seeds':[4]},artifacts=[str(script)],max_runs=20)
            cfg=root/'config.json';cfg.write_text(json.dumps(config));out=root/'out'
            result=experiment(cfg,out);self.assertEqual(result['winner'],2);self.assertEqual(result['holdout']['wins'],1)
            resumed=experiment(cfg,out,resume=True);self.assertEqual(result,resumed)
            partial=out/'train/case000-seed1/config000';(partial/'result.json').unlink()
            result2=experiment(cfg,out,resume=True);self.assertEqual(result['winner'],result2['winner']);self.assertTrue(any(p.name.startswith('config000.interrupted-') for p in partial.parent.iterdir()))
            batch=experiment(cfg,root/'batch',batch=True);self.assertEqual(batch['comparisons']['2']['wins'],2)
            with self.assertRaises(ValueError):
                (out/'train/case000-seed1/config001/output.txt').write_text('tampered');experiment(cfg,out,resume=True)
            config['holdout']['inputs']=['0.in']
            with self.assertRaises(ValueError):validate(config,root)

    def test_timeout_and_failure(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp);inp=root/'input';inp.write_text('x')
            import hashlib
            config=dict(solver=[sys.executable,'-c','import time;time.sleep(2)'],score_regex='(1)',timeout=.05)
            row=run_one(config,'train','config000',0,{},('case000-seed1',inp,hashlib.sha256(b'x').hexdigest(),1),root)
            self.assertEqual(row['status'],'timeout')
            config['solver']=[sys.executable,'-c','raise SystemExit(3)']
            row=run_one(config,'train','config001',1,{},('case000-seed1',inp,hashlib.sha256(b'x').hexdigest(),1),root)
            self.assertEqual(row['status'],'exit_error')


if __name__ == '__main__':
    unittest.main()
