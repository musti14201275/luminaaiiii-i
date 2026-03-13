flask
google-generativeai
gunicornimport os
from flask import Flask, request, jsonify, render_template_string
import google.generativeai as genai

app = Flask(name)

HTML_TEMPLATE = """

<!DOCTYPE html>

<html>
<head>
<title>Lumina AI</title>
<style>
body { font-family: sans-serif; background: #f0f2f5; display: flex; flex-direction: column; align-items: center; padding: 20px; }
#chat { width: 400px; height: 500px; border: 1px solid #ddd; background: #fff; overflow-y: auto; padding: 15px; border-radius: 10px; }
.box { display: flex; gap: 10px; width: 400px; margin-top: 15px; }
input { flex: 1; padding: 10px; border-radius: 20px; border: 1px solid #ccc; }
button { padding: 10px 20px; background: #000; color: #fff; border: none; border-radius: 20px; cursor: pointer; }
</style>
</head>
<body>
<h2>Lumina AI</h2>
<div id="chat"></div>
<div class="box">
<input type="text" id="msg" placeholder="Bir şey yaz...">
<button onclick="send()">Gönder</button>
</div>
<script>
async function send() {
const msg = document.getElementById('msg').value;
if(!msg) return;
document.getElementById('chat').innerHTML += '<p><b>Sen:</b> ' + msg + '</p>';
const res = await fetch('/chat', {
method: 'POST',
headers: {'Content-Type': 'application/json'},
body: JSON.stringify({message: msg})
});
const data = await res.json();
document.getElementById('chat').innerHTML += '<p><b>Lumina:</b> ' + data.reply + '</p>';
document.getElementById('msg').value = '';
}
</script>
</body>
</html>
"""

genai.configure(api_key=os.environ.get("GOOGLE_API_KEY"))
model = genai.GenerativeModel('gemini-pro')

@app.route('/')
def index():
return render_template_string(HTML_TEMPLATE)

@app.route('/chat', methods=['POST'])
def chat():
user_message = request.json.get('message')
try:
response = model.generate_content(user_message)
return jsonify({'reply': response.text})
except Exception as e:
return jsonify({'reply': str(e)}), 500

if name == 'main':
port = int(os.environ.get("PORT", 5000))
app.run(host='0.0.0.0', port=port)
