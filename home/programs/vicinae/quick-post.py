import json
import re
import subprocess
import sys
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen


def post_discord(message):
    if len(message) > 2000:
        print("Discord の投稿は 2000 文字以内にしてください")
        return

    try:
        url = WEBHOOK.read_text().strip()
    except FileNotFoundError:
        print("未設定です。Webhook URL を ~/.config/vicinae/discord-webhook に保存してください")
        return

    if not re.fullmatch(r"https://(?:ptb\.)?discord\.com/api/webhooks/[0-9]+/[\w.-]+", url):
        print("Discord の Webhook URL を確認してください")
        return

    payload = {"content": message, "allowed_mentions": {"parse": []}}
    request = Request(
        url + "?wait=true",
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", "User-Agent": "VicinaeQuickPost/1.0"},
    )
    try:
        with urlopen(request, timeout=10) as response:
            if response.status != 200:
                print("Discord の投稿結果を確認できませんでした")
                return
    except HTTPError as error:
        print(f"Discord への投稿に失敗しました (HTTP {error.code})")
        return
    except OSError:
        print("Discord の投稿結果を確認できませんでした")
        return

    print("Discord に投稿しました")


def main(destination):
    message = sys.argv[1].strip() if len(sys.argv) > 1 else ""
    if not message:
        print("本文を入力してください")
        return

    try:
        if destination == "discord":
            post_discord(message)
        elif destination == "clipboard":
            subprocess.run([WL_COPY], input=message.encode(), check=True)
            print("クリップボードにコピーしました")
    except (OSError, UnicodeError, subprocess.CalledProcessError):
        print("保存先の設定やアクセス権を確認してください")
