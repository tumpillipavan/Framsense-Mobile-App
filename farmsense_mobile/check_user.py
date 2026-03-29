import requests
import json

url = "https://farm-sense-pc7z.onrender.com/auth/users/"
data = {
    "email": "teja@gmail.com",
    "username": "teja_check",
    "password": "Teja#2003",
    "re_password": "Teja#2003"
}

try:
    response = requests.post(url, json=data)
    print(f"Status Code: {response.statusCode}")
    print(f"Response Body: {response.text}")
except Exception as e:
    print(f"Error: {e}")
