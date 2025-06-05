#!/usr/bin/env python3

import requests
import sys

adfs_url = "https://uamtest2.example.com/adfs/oauth2/token"
client_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
client_secret = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx-xxxxx"

headers = {
    'Content-Type': 'application/x-www-form-urlencoded',
}
data = {
    'grant_type': 'client_credentials',
    'response_type': 'token',
    'scope': 'email openid profile',
    'client_id': client_id,
    'client_secret': client_secret
}

def gen_keys(count):
    for i in range(count):
        print(f'\rKeys created: {i}', end='', flush=True)
        r = requests.post(adfs_url, headers=headers, data=data)
        if r.status_code == 200:
            response = r.json()
            access_token = response.get('access_token')
            if access_token:
                with open('./jwt_tokens.txt', 'a') as f:
                    f.write(f"{access_token}\n")
            else:
                print("Access token not found in the response.")
        else:
            print(f"Failed to retrieve access token. Status Code: {r.status_code}")
            print(f"Response: {r.text}")


if __name__ == "__main__":
    if len(sys.argv) == 2:
        count = int(sys.argv[1])
    else:
        count=300 
    gen_keys(count)
    print(f"\nGenerated {count} JWT tokens and saved them to jwt_tokens.txt.")
