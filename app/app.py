from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return """
    <!DOCTYPE html>
    <html lang="fi">
    <head>
        <meta charset="UTF-8">
        <title>AWS Terraform -harjoitus</title>
    </head>
    <body>
        <h1>AWS + Terraform + Docker</h1>
        <p>Oho, sehän toimii.</p>
    </body>
    </html>
    """

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)