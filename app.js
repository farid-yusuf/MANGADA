// MANGADA - konfigurasi Supabase diisi setelah proyek Supabase baru dibuat.
const SUPABASE_URL = "ISI_URL_PROJECT_SUPABASE";
const SUPABASE_ANON_KEY = "ISI_SUPABASE_PUBLISHABLE_KEY";
let db = null;
if (window.supabase && SUPABASE_URL.startsWith("https://") && !SUPABASE_ANON_KEY.startsWith("ISI_")) {
  db = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
}
const initialClasses = [
 {course:"Pendidikan Pancasila",program:"S1 Bimbingan dan Konseling",classroom:"C",count:14},
 {course:"Politik Pertanahan di Indonesia",program:"S1 Ilmu Pemerintahan",classroom:"A",count:3},
 {course:"Pendidikan Antikorupsi",program:"S1 Ilmu Pemerintahan",classroom:"A",count:17},
 {course:"Studi Konstitusi dan Lembaga Negara",program:"S1 Ilmu Pemerintahan",classroom:"A",count:16},
 {course:"Studi Konstitusi dan Lembaga Negara",program:"S1 Ilmu Pemerintahan",classroom:"B",count:16}
];
let currentStudent=null;
const $=id=>document.getElementById(id);
function show(id){["home","student","studentDash","admin","adminDash"].forEach(x=>$(x).classList.toggle("hidden",x!==id));}
function init(){
 const c=$("course"); [...new Set(initialClasses.map(x=>x.course))].forEach(v=>c.add(new Option(v,v)));
 $("classSummary").innerHTML=initialClasses.map(x=>`<p><b>${x.course}</b><br><small>${x.program} · Kelas ${x.classroom} · ${x.count} mahasiswa (jumlah dari daftar awal)</small></p>`).join("");
 $("countStudents").textContent=66;$("countCourses").textContent=4;
 $("course").addEventListener("change",()=>{const course=c.value;$("classroom").innerHTML='<option value="">Pilih kelas</option>';initialClasses.filter(x=>x.course===course).forEach(x=>$("classroom").add(new Option(x.classroom,x.classroom)));});
 $("studentForm").addEventListener("submit",studentLogin);
 $("adminForm").addEventListener("submit",adminLogin);
 updateNetwork();window.addEventListener("online",updateNetwork);window.addEventListener("offline",updateNetwork);
 const saved=localStorage.getItem("mangada-announcement");if(saved){$("tickerText").textContent=saved;$("announcement").value=saved;}
}
function updateNetwork(){const online=navigator.onLine;$("net").textContent=online?"ONLINE":"OFFLINE";$("net").style.color=online?"#b8efcf":"#ffd0a8";}
async function studentLogin(e){
 e.preventDefault();const name=$("sname").value.trim().toUpperCase(),npm=$("npm").value.trim(),course=$("course").value,cls=$("classroom").value;
 $("studentMsg").textContent=""; 
 if(!db){$("studentMsg").textContent="Koneksi database belum diatur. Admin perlu menyelesaikan konfigurasi Supabase.";return;}
 // RPC ini memvalidasi keanggotaan di server. Jangan mengganti dengan pemeriksaan data di browser.
 const {data,error}=await db.rpc("student_gate",{p_npm:npm,p_full_name:name,p_course_name:course,p_class_name:cls});
 if(error||!data||data.allowed!==true){$("studentMsg").textContent="KO... SALAH ANU! Anda tidak terdaftar pada mata kuliah/kelas tersebut.";return;}
 currentStudent={name,npm,course,cls};$("welcome").textContent=name;$("courseInfo").textContent=`${course} · Kelas ${cls}`;show("studentDash");
}
async function adminLogin(e){e.preventDefault();if(!db){$("adminMsg").textContent="Supabase belum dikonfigurasi.";return;}const {data,error}=await db.auth.signInWithPassword({email:$("email").value,password:$("password").value});if(error){$("adminMsg").textContent="Login gagal. Periksa email dan password.";return;} $("adminEmail").textContent=data.user.email;show("adminDash");}
function logoutStudent(){currentStudent=null;show("home");}
async function logoutAdmin(){if(db)await db.auth.signOut();show("home");}
function activity(name){$("activityArea").innerHTML=`<h3>${name}</h3><p class="muted">Belum ada ${name.toLowerCase()} yang dibuka dosen untuk kelas ini. Silakan periksa kembali nanti.</p>`;}
function saveAnnouncement(){const value=$("announcement").value.trim();localStorage.setItem("mangada-announcement",value);$("tickerText").textContent=value;alert("Pengumuman tersimpan pada perangkat ini. Sinkronisasi pengumuman cloud diaktifkan setelah Supabase dikonfigurasi.");}
if("serviceWorker" in navigator)window.addEventListener("load",()=>navigator.serviceWorker.register("./sw.js").catch(console.warn));
init();