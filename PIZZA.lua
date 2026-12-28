
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#090909">
<title>NEX AI</title>

<style>
*{box-sizing:border-box}
body{
 margin:0;background:#090909;color:#fff;
 font-family:Arial,sans-serif
}
header{
 background:#111;padding:20px;
 border-bottom:1px solid #a98235;
 text-align:center
}
.logo{font-size:30px;font-weight:bold;color:#dcb451}
.subtitle{font-size:12px;color:#999;margin-top:7px}
main{max-width:850px;margin:auto;padding:15px}
.toolbar{display:flex;gap:8px;margin-bottom:12px}
select,button,textarea{
 font-family:inherit
}
select{
 flex:1;background:#171717;color:white;
 border:1px solid #80652d;border-radius:10px;padding:12px
}
button{
 border:0;border-radius:10px;padding:12px 17px;
 background:#d5a947;color:#111;font-weight:bold;
 cursor:pointer
}
#clear{background:#252525;color:white}
#chat{
 height:62vh;overflow-y:auto;
 display:flex;flex-direction:column;gap:12px;
 padding:8px
}
.msg{
 white-space:pre-wrap;overflow-wrap:anywhere;
 padding:14px;border-radius:13px;line-height:1.8
}
.user{
 align-self:flex-start;max-width:90%;
 background:#30271a
}
.ai{
 align-self:stretch;background:#171717;
 border:1px solid #554323
}
form{display:flex;gap:8px}
textarea{
 flex:1;min-width:0;resize:none;
 min-height:55px;max-height:150px;
 background:#171717;color:white;
 border:1px solid #80652d;
 border-radius:12px;padding:14px;
 font-size:15px;outline:none
}
#status{color:#dcb451;font-size:12px;padding:10px}
button:disabled{opacity:.5}
footer{text-align:center;color:#777;padding:20px;font-size:12px}
</style>
</head>

<body>

<header>
 <div class="logo">✦ NEX AI</div>
 <div class="subtitle">ذكاء اصطناعي شامل · عالمك للإبداع</div>
</header>

<main>

<div class="toolbar">
<select id="mode">
 <option value="general">مساعد شامل</option>
 <option value="coding">مبرمج محترف</option>
 <option value="writing">كاتب ومبدع</option>
 <option value="study">مدرس وشارح</option>
</select>
<button id="clear" type="button">محادثة جديدة</button>
</div>

<div id="chat">
 <div class="msg ai">
مرحباً بك في NEX AI ✦

أنا مساعدك الذكي. اسألني عن أي موضوع أو اطلب مني كتابة برنامج أو مساعدتك في مشروعك.
 </div>
</div>

<div id="status">جاهز لاستقبال رسالتك</div>

<form id="form">
 <textarea id="prompt" placeholder="اكتب سؤالك هنا..." required></textarea>
 <button id="send" type="submit">إرسال</button>
</form>

</main>

<footer>
NEX AI © 2026
</footer>

<script>
const API_URL = "ضع_رابط_WORKER_هنا";

const chat = document.getElementById("chat");
const form = document.getElementById("form");
const promptBox = document.getElementById("prompt");
const send = document.getElementById("send");
const statusBox = document.getElementById("status");
const mode = document.getElementById("mode");

let history = [];
let busy = false;

const instructions = {
 general:
 "أنت NEX AI، مساعد ذكي شامل. تحدث باللغة التي يطلبها المستخدم، وقدم إجابات دقيقة ومفيدة.",
 coding:
 "أنت NEX AI، خبير برمجة. اكتب أكواداً متكاملة واشرح طريقة تشغيلها وإصلاح أخطائها.",
 writing:
 "أنت NEX AI، مساعد متخصص في الكتابة والإبداع والتحرير.",
 study:
 "أنت NEX AI، مدرس ذكي. اشرح المعلومات بوضوح وبطريقة سهلة."
};

function addMessage(text,type){
 const el = document.createElement("div");
 el.className = "msg " + type;
 el.textContent = text;
 chat.appendChild(el);
 chat.scrollTop = chat.scrollHeight;
 return el;
}

document.getElementById("clear").onclick = ()=>{
 if(busy)return;
 history = [];
 chat.innerHTML = "";
 addMessage("أهلاً بك في محادثة جديدة مع NEX AI ✦","ai");
 statusBox.textContent = "محادثة جديدة";
};

form.addEventListener("submit",async(e)=>{
 e.preventDefault();

 const question = promptBox.value.trim();

 if(!question || busy)return;

 if(!API_URL.startsWith("https://")){
  statusBox.textContent = "ضع رابط Cloudflare Worker أولاً.";
  return;
 }

 busy = true;
 send.disabled = true;

 addMessage(question,"user");
 promptBox.value = "";

 const pending = addMessage("جاري التفكير...","ai");
 statusBox.textContent = "جاري الاتصال بالذكاء الاصطناعي...";

 const newHistory = [
  ...history,
  {role:"user",content:question}
 ];

 try{

  const controller = new AbortController();
  const timeout = setTimeout(()=>controller.abort(),65000);

  let response;

  try{
   response = await fetch(API_URL,{
    method:"POST",
    headers:{"Content-Type":"application/json"},
    body:JSON.stringify({
     messages:[
      {
       role:"system",
       content:instructions[mode.value]
      },
      ...newHistory.slice(-20)
     ]
    }),
    signal:controller.signal
   });
  }finally{
   clearTimeout(timeout);
  }

  const data = await response.json();

  if(!response.ok){
   throw new Error(data.error || "فشل الاتصال بالخادم");
  }

  if(!data.reply){
   throw new Error("لم يصل رد من النموذج");
  }

  pending.textContent = data.reply;

  history = [
   ...newHistory,
   {role:"assistant",content:data.reply}
  ];

  statusBox.textContent = "تم الرد بنجاح ✦";

 }catch(error){

  pending.textContent =
   error.name === "AbortError"
   ? "انتهت مهلة الاتصال. حاول مرة أخرى."
   : "تعذر الاتصال: " + error.message;

  statusBox.textContent = "حدث خطأ أثناء الاتصال.";

 }finally{

  busy = false;
  send.disabled = false;
  chat.scrollTop = chat.scrollHeight;
  promptBox.focus();

 }
});

promptBox.addEventListener("keydown",e=>{
 if(e.key==="Enter" && !e.shiftKey){
  e.preventDefault();
  form.requestSubmit();
 }
});
</script>

</body>
</html>
