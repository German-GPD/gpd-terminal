const ROOT="https://raw.githubusercontent.com/German-GPD/gpd-terminal/main/";
const shells={
 powershell:{title:"Windows PowerShell",desc:"GERMAN-GPD TERMINAL 4.2 — точная версия Fastfetch-inspired из PowerShell 5.1+: цветной логотип, подробная система, железо, установленные приложения, метки [CLI]/[APP], Git, диагностика, процессы и команда speedtest.",file:"powershell/gpd-terminal.ps1",name:"gpd-terminal.ps1",guide:"powershell-gpd-terminal.mb"},
 cmd:{title:"Командная строка Windows (CMD)",desc:"Единая структура GPD для CMD. Сохрани .cmd и запусти из открытого окна командной строки — появятся системная панель и быстрые команды,",file:"cmd/gpd-terminal.cmd",name:"gpd-terminal.cmd",guide:"cmd-gpd-terminal.mb"},
 bash:{title:"Bash",desc:"GERMAN-GPD TERMINAL 4.3 для Bash. Общий POSIX-движок: система, процессор, память, графика, накопители, сеть, обнаруженные инструменты и Git. Команда fl повторяет стартовую панель.",file:"bash/gpd-terminal.bash",name:"gpd-terminal.bash",guide:"bash-gpd-terminal.mb"},
 zsh:{title:"Zsh",desc:"GERMAN-GPD TERMINAL 4.3 для Zsh. Тот же POSIX-движок и оформление, что в Bash: система, процессор, память, графика, накопители, сеть, инструменты и Git.",file:"zsh/gpd-terminal.zsh",name:"gpd-terminal.zsh",guide:"zsh-gpd-terminal.mb"},
 fish:{title:"Fish",desc:"GERMAN-GPD TERMINAL 4.3 для Fish. Использует общее ядро через Bash, чтобы сохранить одинаковый вывод, категории и быстрые команды.",file:"fish/gpd-terminal.fish",name:"gpd-terminal.fish",guide:"fish-gpd-terminal.mb"}
};
let selected="powershell",cache={};
const $=s=>document.querySelector(s);
const output=$("#output");
function line(text,cls=""){const d=document.createElement("div");if(cls)d.className=cls;d.textContent=text;output.appendChild(d);output.scrollTop=output.scrollHeight;}
async function loadConfig(id=selected){const item=shells[id];$("#config-preview").textContent="Loading configuration...";$("#config-state").textContent="FETCHING";try{const r=await fetch(ROOT+item.file);if(!r.ok)throw Error("HTTP "+r.status);cache[id]=await r.text();$("#config-preview").textContent=cache[id].split("\n").slice(0,13).join("\n")+(cache[id].split("\n").length>13?"\n...":"");$("#config-state").textContent="READY";}catch(e){$("#config-preview").textContent="Не удалось загрузить конфиг. Открой файл напрямую в GitHub.";$("#config-state").textContent="OFFLINE";}}
function selectShell(id){if(!shells[id])return;selected=id;$("#install-now").hidden=id!=="powershell";document.querySelectorAll(".tab").forEach(b=>b.classList.toggle("active",b.dataset.shell===id));const item=shells[id];$("#shell-title").textContent=item.title;$("#shell-desc").textContent=item.desc;$("#file-name").textContent=item.name;$("#guide-link").href="https://github.com/German-GPD/gpd-terminal/blob/main/"+item.guide;$("#copy-hint").textContent="Нажми COPY CONFIG — готовый текст попадёт в буфер обмена.";loadConfig(id);}
async function copyConfig(){const item=shells[selected];try{if(!cache[selected]){const r=await fetch(ROOT+item.file);if(!r.ok)throw Error();cache[selected]=await r.text();}await navigator.clipboard.writeText(cache[selected]);$("#copy-config").innerHTML="COPIED ✓";$("#copy-hint").textContent="Готово! Теперь вставь текст туда, куда указывает инструкция.";setTimeout(()=>$("#copy-config").innerHTML="COPY CONFIG <span>⧉</span>",1800);line("Конфиг "+item.name+" скопирован в буфер обмена.","out-success");}catch(e){line("Не удалось скопировать автоматически. Открой конфиг в GitHub и скопируй текст вручную.","out-error");window.open(ROOT+item.file,"_blank","noopener");}}
function help(){line("ДОСТУПНЫЕ КОМАНДЫ","out-success");line("help                 показать эту подсказку");line("shells               список поддерживаемых терминалов");line("use powershell       выбрать PowerShell (можно cmd/bash/zsh/fish)");line("copy                 скопировать конфиг выбранного терминала");line("install              открыть инструкцию по установке");line("about                что такое GERMAN-GPD TERMINAL");line("clear                очистить экран");line("Команды здесь только управляют сайтом. Они НЕ запускаются на твоём компьютере.");}
function run(raw){const value=raw.trim();if(!value)return;line("visitor@gpd:~$ "+value);const [cmd,arg]=value.toLowerCase().split(/\s+/);if(cmd==="help")help();else if(cmd==="shells"){line("Доступные версии:");Object.entries(shells).forEach(([k,v])=>line("  "+k.padEnd(12)+" — "+v.title));}else if(cmd==="use"){if(shells[arg]){selectShell(arg);line("Выбран терминал: "+shells[arg].title,"out-success");}else line("Не знаю такой терминал. Введи: shells","out-error");}else if(cmd==="copy"){copyConfig();}else if(cmd==="install"||cmd==="guide"){const item=shells[selected];line("Открываю простую инструкцию: "+item.guide,"out-success");window.open(item.guide,"_blank","noopener");}else if(cmd==="about"){line("GERMAN-GPD TERMINAL — набор готовых настроек для PowerShell, CMD, Bash, Zsh и Fish.");line("Он показывает полезную информацию при запуске терминала и добавляет короткие команды.");line("Ничего не устанавливает и не отправляет данные в интернет. Конфиг можно прочитать до установки.");}else if(cmd==="clear"){output.innerHTML="";}else if(cmd==="version"){line("GERMAN-GPD TERMINAL 4.3 · PowerShell 4.2 / POSIX 4.3");}else line("Команда не найдена: "+cmd+". Напиши help, чтобы увидеть список.","out-error");}
document.querySelectorAll(".tab").forEach(b=>b.addEventListener("click",()=>selectShell(b.dataset.shell)));
$("#copy-config").addEventListener("click",copyConfig);
$("#copy-config-big").addEventListener("click",()=>{copyConfig();$("#install-now").scrollIntoView({behavior:"smooth",block:"center"});});
$("#command-form").addEventListener("submit",e=>{e.preventDefault();run($("#command-input").value);$("#command-input").value="";});
document.querySelectorAll("[data-command]").forEach(b=>b.addEventListener("click",()=>run(b.dataset.command)));
selectShell("powershell");

const catalogItems=[
["Python","lang","python","Py","python","Python.Python.3.13"],["Java","lang","java","☕","java","EclipseAdoptium.Temurin.21.JDK"],["JavaScript","lang","javascript","JS","node","OpenJS.NodeJS.LTS"],["TypeScript","lang","typescript","TS","tsc","OpenJS.NodeJS.LTS"],["C","lang","c","C","gcc","Brechtsanders.WinLibs.POSIX.UCRT"],["C++","lang","cplusplus","C++","g++","Brechtsanders.WinLibs.POSIX.UCRT"],["C# / .NET","lang","dotnet","C#","dotnet","Microsoft.DotNet.SDK.10"],["PHP","lang","php","PHP","php","PHP.PHP"],["Go","lang","go","Go","go","GoLang.Go"],["Rust","lang","rust","Rs","rustc","Rustlang.Rust.MSVC"],["Ruby","lang","ruby","Rb","ruby","RubyInstallerTeam.RubyWithDevkit"],["Kotlin","lang","kotlin","Kt","kotlinc","JetBrains.Kotlin.Compiler"],["Swift","lang","swift","Sw","swift","Swift.Toolchain"],["Dart / Flutter","lang","dart","Da","flutter","Google.Flutter"],["Lua","lang","lua","Lu","lua","DEVCOM.Lua"],["Perl","lang","perl","Pl","perl","StrawberryPerl.StrawberryPerl"],["R","lang","r","R","Rscript","RProject.R"],["Scala","lang","scala","Sc","scala","VirtusLab.Scala"],["Haskell","lang","haskell","λ","ghc","Haskell.GHC"],["Elixir","lang","elixir","Ex","elixir","Elixir.Elixir"],["Erlang","lang","erlang","Er","erl","Erlang.Erlang"],["Julia","lang","julia","Ju","julia",""],["PowerShell","lang","powershell","PS","pwsh","Microsoft.PowerShell"],
["VS Code","ide","visualstudiocode","VS","code","Microsoft.VisualStudioCode"],["Visual Studio","ide","visualstudio","VS","devenv","Microsoft.VisualStudio.2022.Community"],["WebStorm","ide","webstorm","W","webstorm","JetBrains.WebStorm"],["PyCharm","ide","pycharm","Py","pycharm","JetBrains.PyCharm"],["IntelliJ IDEA","ide","intellijidea","IJ","idea","JetBrains.IntelliJIDEA.Ultimate"],["Rider","ide","jetbrains","R","rider","JetBrains.Rider"],["PhpStorm","ide","phpstorm","Ph","phpstorm","JetBrains.PhpStorm"],["GoLand","ide","goland","Go","goland","JetBrains.GoLand"],["CLion","ide","clion","C","clion","JetBrains.CLion"],["RubyMine","ide","rubymine","Rb","rubymine","JetBrains.RubyMine"],["DataGrip","ide","datagrip","Dg","datagrip","JetBrains.DataGrip"],["DataSpell","ide","dataspell","Ds","dataspell","JetBrains.DataSpell"],["Android Studio","ide","androidstudio","AS","studio","Google.AndroidStudio"],["Fleet","ide","jetbrains","Fl","fleet","JetBrains.Fleet"],["Cursor","ide","cursor","Cu","cursor","Anysphere.Cursor"],["VSCodium","ide","vscodium","VC","codium","VSCodium.VSCodium"],["Sublime Text","ide","sublimetext","ST","subl","SublimeHQ.SublimeText.4"],
["HTML","web","html5","5","html",""],["CSS","web","css3","3","css",""],["Sass","web","sass","Sa","sass","sass.sass"],["Vite","web","vite","V","vite",""],["React","web","react","R","npm",""],["Vue","web","vuedotjs","V","vue",""],["Angular","web","angular","A","ng",""],["Svelte","web","svelte","Sv","svelte",""],["Next.js","web","nextdotjs","N","next",""],["Astro","web","astro","As","astro",""],["Tailwind CSS","web","tailwindcss","Tw","tailwindcss",""],["Webpack","web","webpack","W","webpack",""],["ESLint","web","eslint","E","eslint",""],["Prettier","web","prettier","Pr","prettier",""],
["CMake","build","cmake","CM","cmake","Kitware.CMake"],["Maven","build","apachemaven","M","mvn","Apache.Maven"],["Gradle","build","gradle","G","gradle","Gradle.Gradle"],["MSBuild","build","visualstudio","MS","msbuild","Microsoft.VisualStudio.2022.BuildTools"],["Ninja","build","ninja","N","ninja","Ninja-build.Ninja"],["Make","build","gnu","Mk","make",""],["Bazel","build","bazel","Bz","bazel",""],["Meson","build","meson","Me","meson",""],
["PostgreSQL","db","postgresql","PG","psql","PostgreSQL.PostgreSQL"],["MySQL","db","mysql","MY","mysql","Oracle.MySQL"],["SQLite","db","sqlite","SQ","sqlite3","SQLite.SQLite"],["MongoDB","db","mongodb","M","mongosh","MongoDB.Shell"],["Redis","db","redis","Re","redis-cli","Redis.Redis"],
["Docker","devops","docker","D","docker","Docker.DockerCLI"],["Podman","devops","podman","P","podman","RedHat.Podman"],["Kubernetes","devops","kubernetes","K8","kubectl","Kubernetes.kubectl"],["Helm","devops","helm","H","helm","Helm.Helm"],["Terraform","devops","terraform","Tf","terraform","Hashicorp.Terraform"],["Ansible","devops","ansible","An","ansible","Ansible.Ansible"],["AWS CLI","devops","amazonaws","AWS","aws","Amazon.AWSCLI"],["Azure CLI","devops","microsoftazure","Az","az","Microsoft.AzureCLI"],["Google Cloud","devops","googlecloud","G","gcloud","Google.CloudSDK"],
["Git","tools","git","Git","git","Git.Git"],["GitHub CLI","tools","github","gh","gh","GitHub.cli"],["PowerShell 7","tools","powershell","PS","pwsh","Microsoft.PowerShell"],["FFmpeg","tools","ffmpeg","FF","ffmpeg","Gyan.FFmpeg"],["ADB Platform Tools","tools","android","ADB","adb","Google.PlatformTools"],["CURL","tools","curl","Cu","curl","cURL.cURL"],["OpenSSL","tools","openssl","SSL","openssl","ShiningLight.OpenSSL"],["7-Zip","tools","7zip","7z","7z","7zip.7zip"],["Winget","tools","windows11","W","winget",""],["Chocolatey","tools","chocolatey","Ch","choco","Chocolatey.Chocolatey"],["Scoop","tools","scoop","Sc","scoop","ScoopInstaller.Scoop"]
];
let activeCategory="all";
function renderCatalog(){
 const q=($("#catalog-search").value||"").toLowerCase();
 const filtered=catalogItems.filter(x=>(activeCategory==="all"||x[1]===activeCategory)&&(x[0]+" "+x[2]+" "+x[4]).toLowerCase().includes(q));
 const grid=$("#catalog-grid");grid.innerHTML="";
 if(!filtered.length){grid.innerHTML='<div class="catalog-empty">Ничего не найдено. Попробуй другое название.</div>';return;}
 filtered.forEach(x=>{
  const card=document.createElement("article");card.className="tool-card";
  const logo=document.createElement("span");logo.className="tool-logo";
  const img=document.createElement("img");img.loading="lazy";img.alt=x[0]+" logo";img.src="https://cdn.simpleicons.org/"+x[2]+"/d9dfe4";img.onerror=()=>{img.remove();logo.textContent=x[3];};logo.appendChild(img);
  const meta=document.createElement("span");meta.className="tool-meta";
  const name=document.createElement("b");name.textContent=x[0];
  const info=document.createElement("small");info.textContent=({lang:"ЯЗЫК / SDK",ide:"IDE / EDITOR",web:"WEB / FRAMEWORK",build:"BUILD TOOL",db:"DATABASE",devops:"DEVOPS",tools:"UTILITY"})[x[1]]+" · "+(x[5]?"OPTIONAL":"PROJECT / MANUAL");
  meta.append(name,info);
  const dot=document.createElement("i");dot.className="dot dot-none";dot.title="Статус этого компьютера не проверяется сайтом";
  card.append(logo,meta,dot);
  card.title=x[5]?"Нажми, чтобы скопировать команду установки":"Инструмент определяется по файлам проекта или устанавливается через менеджер пакетов";
  card.addEventListener("click",async()=>{
   let cmd=x[5]?"winget install --id "+x[5]+" -e":"# "+x[0]+" — установка зависит от платформы / менеджера пакетов";
   try{await navigator.clipboard.writeText(cmd);line("Команда скопирована: "+cmd,"out-success");}
   catch(e){line(cmd,"out-success");}
  });
  grid.appendChild(card);
 });
}
document.querySelectorAll(".catalog-tab").forEach(b=>b.addEventListener("click",()=>{activeCategory=b.dataset.category;document.querySelectorAll(".catalog-tab").forEach(x=>x.classList.toggle("active",x===b));renderCatalog();}));
$("#catalog-search").addEventListener("input",renderCatalog);
renderCatalog();


document.querySelectorAll("[data-copy-prompt]").forEach(button=>button.addEventListener("click",async()=>{
 const target=document.getElementById(button.dataset.copyPrompt);
 if(!target)return;
 const original=button.innerHTML;
 try{await navigator.clipboard.writeText(target.textContent);button.textContent="COPIED ✓";}
 catch(e){button.textContent="COPY FAILED — SELECT TEXT";}
 setTimeout(()=>button.innerHTML=original,1800);
}));
