


<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>NEX AI</title>
<style>
*{box-sizing:border-box}
body{
 margin:0;background:#090909;color:#f5f5f5;
 font-family:Arial,sans-serif;min-height:100vh
}
header{
 padding:20px;text-align:center;
 border-bottom:1px solid #9c782e;
 background:#111
}
.logo{font-size:29px;font-weight:bold;color:#d8ad4c}
.sub{color:#999;font-size:12px;margin-top:7px}
main{max-width:850px;margin:auto;padding:15px}
#chat{
 height:65vh;overflow-y:auto;padding:12px;
 display:flex;flex-direction:column;gap:13px
}
.msg{
 padding:13px 15px;border-radius:13px;
 line-height:1.8;white-space:pre-wrap;
 overflow-wrap:anywhere
}
.user{background:#292318;align-self:flex-start;max-width:90%}
.ai{background:#171717;border:1px solid #51401f;align-self:stretch}
#status{color:#c9a64c;font-size:12px;padding:5px}
.controls{display:flex;gap:8px;margin-bottom:10px}
select{
 background:#171717;color:white;border:1px solid #76602d;
 padding:11px;border-radius:9px;flex:1
}
form{display:flex;gap:8px}
textarea{
 flex:1;resize:none;min-height:55px;max-height:150px;
 padding:14px;border-radius:12px;
 border:1px solid #80652d;background:#151515;
 color:white;font-size:15px;outline:none
}
button{
 background:#c69b40;color:#111;border:0;
 border-radius:10px;padding:12px 17px;
 font-weight:bold;cursor:pointer
}
button:disabled{opacity:.5}
#clear{background:#292929;color:#ddd}
footer{text-align:center;color:#777;font-size:11px;padding:15px}
</style>
</head>
<body>
<header>
 <div class="logo">✦ NEX AI</div>
 <div class="sub">ذكاء اصطناعي للمحادثة والإبداع والبرمجة</div>
</header>
<main>
 <div class="controls">
  <select id="mode">
   <option value="general">مساعد شامل</option>
   <option value="coding">مبرمج محترف</option>
   <option value="writing">كاتب ومبدع</option>
   <option value="study">شرح وتعليم</option>
  </select>
  <button id="clear" type="button">مسح</button>
 </div>
 <div id="chat">
  <div class="msg ai">مرحباً بك في NEX AI ✦
أنا مساعدك الذكي. اكتب سؤالك لنبدأ.</div>
 </div>
 <div id="status"></div>
 <form id="form">
  <textarea id="prompt" placeholder="اكتب رسالتك هنا..." required></textarea>
  <button id="send">إرسال</button>
 </form>
</main>
<footer>NEX AI · Powered by AI Models</footer>
<script>
const chat=document.getElementById("chat");
const form=document.getElementById("form");
const promptBox=document.getElementById("prompt");
const statusBox=document.getElementById("status");
const send=document.getElementById("send");
const mode=document.getElementById("mode");
let history=[];

function addMessage(text,kind){
 const el=document.createElement("div");
 el.className="msg "+kind;
 el.textContent=text;
 chat.appendChild(el);
 chat.scrollTop=chat.scrollHeight;
 return el;
}

document.getElementById("clear").onclick=()=>{
 history=[];
 chat.innerHTML="";
 addMessage("بدأت محادثة جديدة ✦","ai");
 statusBox.textContent="";
};

form.onsubmit=async(e)=>{
 e.preventDefault();
 const question=promptBox.value.trim();
 if(!question || send.disabled)return;

 addMessage(question,"user");
 history.push({role:"user",content:question});
 promptBox.value="";
 send.disabled=true;
 statusBox.textContent="جاري التفكير...";

 const answer=addMessage("...","ai");

 const instructions={
  general:"أنت مساعد ذكاء اصطناعي شامل. أجب بوضوح وصدق وباللغة التي يستخدمها الشخص.",
  coding:"أنت مساعد برمجة خبير. قدم أكواداً كاملة واشرح طريقة تشغيلها.",
  writing:"أنت مساعد متخصص في الكتابة والإبداع والتحرير.",
  study:"أنت مدرس يشرح المواضيع بطريقة سهلة وخطوة بخطوة."
 };

 try{
  const response=await fetch("/api/chat",{
   method:"POST",
   headers:{"Content-Type":"application/json"},
   body:JSON.stringify({
    messages:[
     {role:"system",content:instructions[mode.value]},
     ...history.slice(-20)
    ]
   })
  });

  if(!response.ok){
   throw new Error("خطأ في الاتصال: "+response.status);
  }

  const data=await response.json();
  const result=data.reply;

  if(!result)throw new Error("لم يصل رد من النموذج.");

  answer.textContent=result;
  history.push({role:"assistant",content:result});

 }catch(err){
  answer.textContent="تعذر الاتصال بالذكاء الاصطناعي.\n"+err.message;
  history.pop();
 }finally{
  send.disabled=false;
  statusBox.textContent="";
  promptBox.focus();
 }
};

promptBox.addEventListener("keydown",e=>{
 if(e.key==="Enter"&&!e.shiftKey){
  e.preventDefault();
  form.requestSubmit();
 }
});
</script>
</body>
</html>
