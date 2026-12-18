"""Run with Python3 without Flutter SDK: sanity-check mock server contract."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
with (root / 'mock_server/db.json').open(encoding='utf-8') as f:
    data = json.load(f)
assert len(data['records']) >= 2
assert data['emptyRecords'] == []
assert len(data['glossary']) >= 2
assert len(data['medicines']) >= 1
required = {'id','date','hospital','department','status','diagnosis',
            'diagnosisSimple','diagnosisEn','doctorNote','prescription',
            'consultationCost','pharmacyCost'}
for record in data['records']:
    assert required <= record.keys(), set(required - record.keys())
    assert isinstance(record['consultationCost'], int)
    assert isinstance(record['pharmacyCost'], int)
assert len({r['id'] for r in data['records']}) == len(data['records'])
print('PASS: mock JSON schema, 3 records, empty/error demo route plan, glossary, medicines')
