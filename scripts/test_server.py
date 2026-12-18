"""Real HTTP integration test against the dependency-free classroom server.
Uses a temporary DB and does not mutate the submitted db.json.
"""
import json, os, pathlib, subprocess, tempfile, urllib.request, urllib.error, shutil, sys, socket, time
root = pathlib.Path(__file__).resolve().parent.parent
with tempfile.TemporaryDirectory() as tmp:
    db = pathlib.Path(tmp) / 'db.json'
    shutil.copyfile(root/'mock_server/db.json', db)
    use_json_server = '--json-server' in sys.argv
    if use_json_server:
        with socket.socket() as sock:
            sock.bind(('127.0.0.1',0))
            port = sock.getsockname()[1]
        command = ['node',str(root/'mock_server/node_modules/json-server/lib/bin.js'),str(db),'--host','127.0.0.1','--port',str(port)]
    else:
        command = ['node',str(root/'mock_server/server.mjs')]
    proc = subprocess.Popen(command, env={**os.environ,'DEMO_DB_PATH':str(db),'PORT':'0','HOST':'127.0.0.1'},stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    try:
        if use_json_server:
            base=f'http://127.0.0.1:{port}'
            for _ in range(80):
                try:
                    urllib.request.urlopen(base+'/records',timeout=.2).close()
                    break
                except OSError:
                    if proc.poll() is not None: raise RuntimeError(proc.stderr.read())
                    time.sleep(.1)
            else: raise RuntimeError('Server start timed out')
        else:
            base = proc.stdout.readline().strip().split('Demo REST server: ',1)[1]
        def request(path, method='GET', body=None, expected=200):
            req=urllib.request.Request(base+path, data=None if body is None else json.dumps(body,ensure_ascii=False).encode(), headers={'Content-Type':'application/json'},method=method)
            try:
                with urllib.request.urlopen(req,timeout=5) as r: status=r.status; data=r.read()
            except urllib.error.HTTPError as e: status=e.code; data=e.read()
            assert status in (expected if isinstance(expected,tuple) else (expected,)),(method,path,status,expected,data)
            print(f'PASS {method} {path} => {status}')
            return json.loads(data) if data else None
        assert len(request('/records')) == 3
        assert request('/emptyRecords') == []
        assert len(request('/glossary')) == 3
        assert len(request('/medicines')) == 2
        request('/intentionallyMissingRecords', expected=404)
        old = request('/plans')
        if not use_json_server: request('/plans','POST',{'name':'','time':'25:00'},400)
        created = request('/plans','POST',{'name':'테스트 일정','time':'09:00','note':'테스트','completedOn':''},201)
        path='/plans/'+created['id']
        assert request(path)['name']=='테스트 일정'
        updated = request(path,'PATCH',{'time':'10:30','completedOn':'2026-12-18'},200)
        assert updated['time']=='10:30' and updated['completedOn']=='2026-12-18'
        assert any(p['id']==created['id'] and p['time']=='10:30' for p in json.loads(db.read_text())['plans'])
        request(path,'DELETE',expected=(200,204))
        request(path,expected=404)
        assert request('/plans')==old
        print('PASS isolated DB persistence and restoration')
    finally:
        proc.terminate()
        proc.wait(timeout=5)
