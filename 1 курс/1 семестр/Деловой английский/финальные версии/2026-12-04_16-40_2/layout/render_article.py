from pathlib import Path
import re,sys

def esc(s):
 chars={'\\':r'\textbackslash{}','&':r'\&','%':r'\%','$':r'\$','#':r'\#','_':r'\_','{':r'\{','}':r'\}','~':r'\textasciitilde{}','^':r'\textasciicircum{}'}
 return ''.join(chars.get(c,c) for c in s)
def inline(s):
 out=[]
 for p in re.split(r'(https?://[^\s]+)',s):
  if p.startswith(('http://','https://')):
   out.append(r'\url{'+p.rstrip('.')+'}'+('.' if p.endswith('.') else ''))
  else:
   parts=re.split(r'(\*\*.*?\*\*)',p)
   out.append(''.join(r'\textbf{'+esc(t[2:-2])+'}' if t.startswith('**') and t.endswith('**') else esc(t) for t in parts))
 return ''.join(out)
def convert(folder):
 lines=(folder/'article.md').read_text(encoding='utf-8').splitlines();out=[];i=0;caption=None;refs=False;authors=False
 while i<len(lines):
  s=lines[i].strip();i+=1
  if not s:continue
  if s=='<!-- newpage -->':out.append(r'\newpage');continue
  if s.startswith('# '):out.append(r'\begin{center}'+inline(s[2:])+r'\end{center}');continue
  if s.startswith('***') and s.endswith('***'):out.append(r'\begin{center}\textbf{\textit{'+esc(s[3:-3])+r'}}\end{center}');continue
  if s.startswith('*') and not s.startswith('**') and s.endswith('*'):out.append(r'\begin{center}\textit{'+esc(s[1:-1])+r'}\end{center}');continue
  if s.startswith('## '):
   title=s[3:];refs=title=='References';authors=title in ['ДАННЫЕ ОБ АВТОРАХ','ABOUT THE AUTHORS'];out.append(r'\articleheading{'+esc(title)+'}');continue
  if re.match(r'^Table \d+\.\s',s):caption=re.sub(r'^Table \d+\.\s*','',s);continue
  if s.startswith('|'):
   rows=[];i-=1
   while i<len(lines) and lines[i].strip().startswith('|'):
    row=[c.strip() for c in lines[i].strip().strip('|').split('|')];i+=1
    if not all(re.fullmatch(r':?-+:?',c) for c in row):rows.append(row)
   n=len(rows[0]);out.append(r'\begin{table}[H]\centering\caption{'+inline(caption or '')+'}')
   out.append(r'\begin{tabularx}{\linewidth}{@{}'+r'>{\raggedright\arraybackslash}X'*n+r'@{}}\toprule')
   out.append(' & '.join(r'\textbf{'+inline(c)+'}' for c in rows[0])+r' \\ \midrule')
   for row in rows[1:]:out.append(' & '.join(inline(c) for c in row)+r' \\')
   out.append(r'\bottomrule\end{tabularx}\end{table}');caption=None;continue
  m=re.fullmatch(r'!\[(.*?)\]\((.*?)\)',s)
  if m:
   content=(r'\input{'+m[2]+'}') if m[2].endswith('.tex') else (r'\includegraphics[width=0.82\linewidth]{'+m[2]+'}')
   out.append(r'\begin{figure}[H]\centering'+content+r'\caption{'+inline(re.sub(r'^Fig\. \d+\.\s*','',m[1]))+r'}\end{figure}');continue
  if refs:
   m=re.match(r'^\[(\d+)\]\s+(.*)',s)
   if not m:raise ValueError(s)
   out.append(m[1]+'. '+inline(m[2])+r'\par');continue
  if authors:out.append(r'\noindent '+inline(s)+r'\par');continue
  out.append(inline(s)+r'\par')
 (folder/'article-body.tex').write_text('\n'.join(out)+'\n',encoding='utf-8',newline='\n')
if __name__=='__main__':convert(Path(sys.argv[1]).resolve())
