import requests
import time

base = 'http://127.0.0.1:8000'
print('health', requests.get(base + '/').status_code)
print(requests.get(base + '/').json())

unique_suffix = str(int(time.time()))
payload = {
    'email': f'testuser{unique_suffix}@example.com',
    'password': 'Test123456!',
    'name': 'Test User'
}
print('signup payload', payload)
r = requests.post(base + '/auth/signup', json=payload)
print('signup status', r.status_code)
print(r.json() if r.headers.get('content-type', '').startswith('application/json') else r.text)

if r.status_code == 200:
    id_token = r.json().get('idToken')
    headers = {'Authorization': f'Bearer {id_token}'}
    profile = requests.get(base + '/users/me', headers=headers)
    print('profile status', profile.status_code)
    print(profile.json() if profile.headers.get('content-type', '').startswith('application/json') else profile.text)

    login_payload = {'email': payload['email'], 'password': payload['password']}
    login = requests.post(base + '/auth/login', json=login_payload)
    print('login status', login.status_code)
    print(login.json() if login.headers.get('content-type', '').startswith('application/json') else login.text)
