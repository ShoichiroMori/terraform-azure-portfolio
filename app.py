from flask import Flask

app = Flask(__name__)

@app.get("/")
def home():
    return """
    <!doctype html>
    <html lang="ja">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Azure Terraform Portfolio</title>
        <style>
          body { font-family: sans-serif; max-width: 760px; margin: 4rem auto; padding: 0 1rem; color: #243047; }
          h1 { color: #0078d4; }
          code { background: #f2f4f7; padding: .2rem .4rem; }
        </style>
      </head>
      <body>
        <h1>Azure Terraform Portfolio</h1>
        <p>Terraformで構築したAzure上のサンプルWebアプリです。</p>
        <h2>構成</h2>
        <ul>
          <li>リージョン: Japan East</li>
          <li>Virtual Network: <code>10.20.0.0/16</code></li>
          <li>App Service: Linux / Python</li>
          <li>HTTPSを必須化</li>
        </ul>
        <p>このページはAzure App Serviceで稼働しています。</p>
      </body>
    </html>
    """

@app.get("/health")
def health():
    return {"status": "ok"}
