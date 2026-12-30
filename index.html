
import os
import uuid
import sqlite3
import hashlib
import secrets
import json
import urllib.request
from datetime import datetime, timezone

from fastapi import (
    FastAPI, HTTPException, Depends,
    UploadFile, File, Form
)
from fastapi.responses import HTMLResponse, FileResponse
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel
from pathlib import Path

APP_NAME = "SAREEH"
DB = "sareeh.db"
UPLOAD_DIR = Path("uploads")
UPLOAD_DIR.mkdir(exist_ok=True)

app = FastAPI(title="SAREEH Chat API")
security = HTTPBearer()

MAX_FILE_SIZE = 8 * 1024 * 1024
ALLOWED = {
    ".jpg", ".jpeg", ".png", ".webp", ".pdf"
}


def connect():
    db = sqlite3.connect(DB)
    db.row_factory = sqlite3.Row
    return db


def initialize():
    db = connect()
    db.executescript("""
    CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS sessions (
        token TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL
    );

    CREATE TABLE IF NOT EXISTS messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender INTEGER NOT NULL,
        receiver INTEGER NOT NULL,
        content TEXT DEFAULT '',
        attachment TEXT DEFAULT '',
        created_at TEXT NOT NULL
    );
    """)
    db.commit()
    db.close()


initialize()


def password_hash(password):
    salt = secrets.token_hex(16)
    hashed = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode(),
        salt.encode(),
        200000
    ).hex()
    return salt + "$" + hashed


def check_password(password, stored):
    try:
        salt, hashed = stored.split("$")
        test = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode(),
            salt.encode(),
            200000
        ).hex()
        return secrets.compare_digest(test, hashed)
    except Exception:
        return False


def get_user(credentials: HTTPAuthorizationCredentials = Depends(security)):
    db = connect()
    row = db.execute("""
        SELECT users.id, users.username
        FROM sessions
        JOIN users ON users.id = sessions.user_id
        WHERE sessions.token = ?
    """, (credentials.credentials,)).fetchone()
    db.close()

    if not row:
        raise HTTPException(401, "Invalid session")

    return dict(row)


class Account(BaseModel):
    username: str
    password: str


class Message(BaseModel):
    receiver: str
    content: str


@app.get("/", response_class=HTMLResponse)
def home():
    return HTML


@app.post("/api/register")
def register(data: Account):
    username = data.username.strip().lower()

    if len(username) < 3 or len(username) > 24:
        raise HTTPException(400, "Username must be 3-24 characters")

    if not username.replace("_", "").isalnum():
        raise HTTPException(400, "Invalid username")

    if len(data.password) < 10:
        raise HTTPException(400, "Password must be at least 10 characters")

    db = connect()

    try:
        hashed = password_hash(data.password)
        db.execute(
            "INSERT INTO users(username,password) VALUES(?,?)",
            (username, hashed)
        )
        db.commit()
    except sqlite3.IntegrityError:
        db.close()
        raise HTTPException(409, "Username already exists")

    user = db.execute(
        "SELECT id FROM users WHERE username=?",
        (username,)
    ).fetchone()

    token = secrets.token_urlsafe(40)
    db.execute(
        "INSERT INTO sessions(token,user_id) VALUES(?,?)",
        (token, user["id"])
    )
    db.commit()
    db.close()

    return {"token": token, "username": username}


@app.post("/api/login")
def login(data: Account):
    db = connect()
    user = db.execute(
        "SELECT * FROM users WHERE username=?",
        (data.username.strip().lower(),)
    ).fetchone()

    if not user or not check_password(data.password, user["password"]):
        db.close()
        raise HTTPException(401, "Incorrect login")

    token = secrets.token_urlsafe(40)

    db.execute(
        "INSERT INTO sessions(token,user_id) VALUES(?,?)",
        (token, user["id"])
    )
    db.commit()
    db.close()

    return {"token": token, "username": user["username"]}


@app.get("/api/me")
def me(user=Depends(get_user)):
    return user


@app.post("/api/messages")
def send_message(data: Message, user=Depends(get_user)):
    receiver_name = data.receiver.strip().lower()
    content = data.content.strip()

    if not content or len(content) > 5000:
        raise HTTPException(400, "Invalid message")

    db = connect()
    receiver = db.execute(
        "SELECT id FROM users WHERE username=?",
        (receiver_name,)
    ).fetchone()

    if not receiver:
        db.close()
        raise HTTPException(404, "User not found")

    if receiver["id"] == user["id"]:
        db.close()
        raise HTTPException(400, "Cannot message yourself")

    db.execute("""
        INSERT INTO messages
        (sender, receiver, content, created_at)
        VALUES (?, ?, ?, ?)
    """, (
        user["id"],
        receiver["id"],
        content,
        datetime.now(timezone.utc).isoformat()
    ))

    db.commit()
    db.close()

    return {"success": True}


@app.get("/api/messages/{username}")
def get_messages(username: str, user=Depends(get_user)):
    db = connect()

    other = db.execute(
        "SELECT id FROM users WHERE username=?",
        (username.lower(),)
    ).fetchone()

    if not other:
        db.close()
        raise HTTPException(404, "User not found")

    rows = db.execute("""
        SELECT
            messages.id,
            messages.content,
            messages.attachment,
            messages.created_at,
            sender.username AS sender
        FROM messages
        JOIN users AS sender ON sender.id = messages.sender
        WHERE
            (messages.sender=? AND messages.receiver=?)
            OR
            (messages.sender=? AND messages.receiver=?)
        ORDER BY messages.id ASC
        LIMIT 200
    """, (
        user["id"], other["id"],
        other["id"], user["id"]
    )).fetchall()

    db.close()

    return [dict(row) for row in rows]


@app.post("/api/upload")
async def upload(
    receiver: str = Form(...),
    file: UploadFile = File(...),
    user=Depends(get_user)
):
    ext = Path(file.filename or "").suffix.lower()

    if ext not in ALLOWED:
        raise HTTPException(400, "File type not allowed")

    data = await file.read(MAX_FILE_SIZE + 1)

    if len(data) > MAX_FILE_SIZE:
        raise HTTPException(413, "File too large")

    db = connect()
    other = db.execute(
        "SELECT id FROM users WHERE username=?",
        (receiver.lower(),)
    ).fetchone()

    if not other:
        db.close()
        raise HTTPException(404, "User not found")

    filename = uuid.uuid4().hex + ext
    path = UPLOAD_DIR / filename
    path.write_bytes(data)

    db.execute("""
        INSERT INTO messages
        (sender, receiver, content, attachment, created_at)
        VALUES (?, ?, ?, ?, ?)
    """, (
        user["id"],
        other["id"],
        "Attachment",
        filename,
        datetime.now(timezone.utc).isoformat()
    ))

    db.commit()
    db.close()

    return {"success": True}


@app.get("/api/files/{filename}")
def get_file(filename: str, user=Depends(get_user)):
    db = connect()
    row = db.execute("""
        SELECT id FROM messages
        WHERE attachment=?
        AND (sender=? OR receiver=?)
    """, (filename, user["id"], user["id"])).fetchone()
    db.close()

    if not row:
        raise HTTPException(404, "File not found")

    path = UPLOAD_DIR / filename

    if not path.exists():
        raise HTTPException(404, "File missing")

    return FileResponse(path)


@app.post("/api/ai")
def ai_reply(username: str, user=Depends(get_user)):
    api_key = os.environ.get("OPENAI_API_KEY")

    if not api_key:
        raise HTTPException(503, "AI is not configured")

    db = connect()
    other = db.execute(
        "SELECT id FROM users WHERE username=?",
        (username.lower(),)
    ).fetchone()

    if not other:
        db.close()
        raise HTTPException(404, "User not found")

    rows = db.execute("""
        SELECT u.username, m.content
        FROM messages m
        JOIN users u ON u.id=m.sender
        WHERE
            (m.sender=? AND m.receiver=?)
            OR
            (m.sender=? AND m.receiver=?)
        ORDER BY m.id DESC LIMIT 15
    """, (
        user["id"], other["id"],
        other["id"], user["id"]
    )).fetchall()
    db.close()

    history = "\n".join(
        f'{r["username"]}: {r["content"]}'
        for r in reversed(rows)
    )

    payload = {
        "model": os.environ.get("OPENAI_MODEL", "gpt-4.1-mini"),
        "instructions": (
            "You are a helpful Arabic messaging assistant. "
            "Suggest a short, natural reply. "
            "Do not send messages yourself."
        ),
        "input": history
    }

    request = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=json.dumps(payload).encode(),
        headers={
            "Authorization": "Bearer " + api_key,
            "Content-Type": "application/json"
        },
        method="POST"
    )

    try:
        with urllib.request.urlopen(request, timeout=45) as response:
            result = json.loads(response.read())

        answer = result.get("output_text", "")

        if not answer:
            for item in result.get("output", []):
                for part in item.get("content", []):
                    if part.get("type") == "output_text":
                        answer += part.get("text", "")

        return {"suggestion": answer}

    except Exception:
        raise HTTPException(502, "AI service unavailable")


HTML = r"""
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>SAREEH | صريح</title>
<style>
*{box-sizing:border-box}
body{
margin:0;background:#10131c;color:white;
font-family:Arial,sans-serif
}
header{
padding:20px;background:#191e2b;
font-size:25px;font-weight:bold;
text-align:center;color:#8ba8ff
}
main{max-width:650px;margin:auto;padding:18px}
.panel{
background:#191e2b;border-radius:16px;
padding:18px;margin-bottom:15px
}
input,button,textarea{
width:100%;padding:14px;margin:6px 0;
border:0;border-radius:10px;font-size:15px
}
input,textarea{background:#292f40;color:white}
button{
background:#6685f5;color:white;
font-weight:bold;cursor:pointer
}
.messages{
height:350px;overflow-y:auto;
background:#111722;border-radius:12px;padding:12px
}
.msg{
background:#30394d;padding:12px;
border-radius:12px;margin:8px 0;
overflow-wrap:anywhere
}
.mine{background:#354c85}
.small{font-size:12px;color:#aeb8cc}
.hidden{display:none}
a{color:#9bb5ff}
</style>
</head>
<body>
<header>SAREEH | صريح</header>
<main>
<section id="auth" class="panel">
<h3>تسجيل الدخول أو إنشاء حساب</h3>
<input id="username" placeholder="اسم المستخدم">
<input id="password" type="password" placeholder="كلمة المرور">
<button onclick="register()">إنشاء حساب</button>
<button onclick="login()">دخول</button>
<p id="status"></p>
</section>

<section id="chat" class="hidden">
<div class="panel">
<h3>المحادثة</h3>
<input id="peer" placeholder="اسم المستخدم الآخر">
<button onclick="openChat()">فتح المحادثة</button>
</div>

<div class="panel">
<div id="messages" class="messages"></div>
<textarea id="content" placeholder="اكتب رسالتك..."></textarea>
<button onclick="sendMessage()">إرسال الرسالة</button>

<input type="file" id="file" accept=".jpg,.jpeg,.png,.webp,.pdf">
<button onclick="sendFile()">إرسال صورة أو ورقة</button>
<button onclick="suggest()">اقتراح رد بالذكاء الاصطناعي</button>
<textarea id="suggestion" placeholder="اقتراح الذكاء الاصطناعي"></textarea>
<button onclick="sendSuggestion()">إرسال الاقتراح</button>
</div>
</section>
</main>

<script>
let token = localStorage.getItem("sareeh_token");
let timer = null;

async function api(url, method="GET", data=null){
let headers={"Authorization":"Bearer "+token};
if(data && !(data instanceof FormData))
headers["Content-Type"]="application/json";

let response=await fetch(url,{
method,headers,
body:data ? (data instanceof FormData ? data : JSON.stringify(data)) : null
});
let result=await response.json();
if(!response.ok) throw new Error(result.detail || "Error");
return result;
}

async function register(){
try{
let r=await fetch("/api/register",{
method:"POST",
headers:{"Content-Type":"application/json"},
body:JSON.stringify({
username:username.value,password:password.value
})
});
let data=await r.json();
if(!r.ok) throw new Error(data.detail);
token=data.token;
localStorage.setItem("sareeh_token",token);
start();
}catch(e){status.textContent=e.message}
}

async function login(){
try{
let r=await fetch("/api/login",{
method:"POST",
headers:{"Content-Type":"application/json"},
body:JSON.stringify({
username:username.value,password:password.value
})
});
let data=await r.json();
if(!r.ok) throw new Error(data.detail);
token=data.token;
localStorage.setItem("sareeh_token",token);
start();
}catch(e){status.textContent=e.message}
}

async function start(){
try{
await api("/api/me");
auth.classList.add("hidden");
chat.classList.remove("hidden");
}catch(e){
localStorage.removeItem("sareeh_token");
token=null;
}
}

async function openChat(){
if(!peer.value.trim()) return;
if(timer) clearInterval(timer);
await refresh();
timer=setInterval(refresh,2500);
}

async function refresh(){
try{
let rows=await api("/api/messages/"+encodeURIComponent(peer.value));
messages.innerHTML="";
for(let m of rows){
let div=document.createElement("div");
div.className="msg "+(m.sender===username.value.toLowerCase()?"mine":"");
let name=document.createElement("b");
name.textContent=m.sender;
let text=document.createElement("div");
text.textContent=m.content;
div.append(name,text);
if(m.attachment){
let link=document.createElement("a");
link.href="/api/files/"+encodeURIComponent(m.attachment);
link.textContent="فتح المرفق";
link.target="_blank";
link.onclick=(e)=>{
e.preventDefault();
downloadFile(m.attachment);
};
div.append(link);
}
messages.append(div);
}
messages.scrollTop=messages.scrollHeight;
}catch(e){}
}

async function downloadFile(filename){
let response=await fetch("/api/files/"+encodeURIComponent(filename),{
headers:{"Authorization":"Bearer "+token}
});
if(!response.ok) return alert("تعذر فتح الملف");
let blob=await response.blob();
let url=URL.createObjectURL(blob);
let a=document.createElement("a");
a.href=url;
a.download=filename;
a.click();
URL.revokeObjectURL(url);
}

async function sendMessage(){
try{
await api("/api/messages","POST",{
receiver:peer.value,content:content.value
});
content.value="";
await refresh();
}catch(e){alert(e.message)}
}

async function sendFile(){
try{
let selected=file.files[0];
if(!selected) return alert("اختر ملفاً أولاً");
let data=new FormData();
data.append("receiver",peer.value);
data.append("file",selected);
await api("/api/upload","POST",data);
file.value="";
await refresh();
}catch(e){alert(e.message)}
}

async function suggest(){
try{
let result=await api(
"/api/ai?username="+encodeURIComponent(peer.value),
"POST"
);
suggestion.value=result.suggestion;
}catch(e){alert(e.message)}
}

async function sendSuggestion(){
if(!suggestion.value.trim()) return;
await api("/api/messages","POST",{
receiver:peer.value,content:suggestion.value
});
suggestion.value="";
await refresh();
}

if(token) start();
</script>
</body>
</html>
"""
