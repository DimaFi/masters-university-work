"""Convert the deliberately small Markdown subset used by article.md to LaTeX.
Markdown is authoritative. This script does not claim general Markdown support.
"""
from pathlib import Path
import re, sys

def esc(s):
    chars={'\\':r'\textbackslash{}','&':r'\&','%':r'\%','$':r'\$','#':r'\#','_':r'\_','{':r'\{','}':r'\}','~':r'\textasciitilde{}','^':r'\textasciicircum{}'}
    return ''.join(chars.get(c,c) for c in s)

def inline(s):
    parts=re.split(r'(https?://[^\s]+)',s)
    return ''.join(r'\url{'+p.rstrip('.')+'}'+('.' if p.endswith('.') else '') if p.startswith(('http://','https://')) else esc(p) for p in parts)

def convert(folder):
    lines=(folder/'article.md').read_text(encoding='utf-8').splitlines()
    out=[];i=0;refs=False;abstract=False;caption=None
    while i<len(lines):
        s=lines[i].strip()
        if not s or s.startswith('# '): i+=1;continue
        if s=='## Abstract': out.append(r'\begin{abstract}');abstract=True;i+=1;continue
        if abstract and s.startswith('**Keywords:**'):
            out.append(r'\end{abstract}');abstract=False
            out.append(r'\noindent\textbf{Keywords:} '+inline(s.removeprefix('**Keywords:**').strip())+'\n');i+=1;continue
        if s=='## References':
            out.append(r'\begin{thebibliography}{9}\small\raggedright');refs=True;i+=1;continue
        if s.startswith('### '):out.append(r'\subsection{'+inline(re.sub(r'^\d+\.\d+\s+','',s[4:]))+'}');i+=1;continue
        if s.startswith('## '):out.append(r'\section{'+inline(re.sub(r'^\d+\s+','',s[3:]))+'}');i+=1;continue
        if re.match(r'^Table \d+\.\s',s):caption=re.sub(r'^Table \d+\.\s*','',s);i+=1;continue
        if s.startswith('|'):
            rows=[]
            while i<len(lines) and lines[i].strip().startswith('|'):
                row=[c.strip() for c in lines[i].strip().strip('|').split('|')]
                if not all(re.fullmatch(r':?-+:?',c) for c in row):rows.append(row)
                i+=1
            n=len(rows[0]); widths=([0.32,0.28,0.40] if n==3 else [0.15,0.23,0.28,0.24])
            spec='@{}'+''.join('>{\\raggedright\\arraybackslash}p{'+str(w-0.015)+r'\linewidth}' for w in widths)+'@{}'
            out.append(r'\begin{table}[H]\centering\small')
            out.append(r'\caption{'+inline(caption or '')+'}')
            out.append(r'\begin{tabularx}{\linewidth}{@{}'+r'>{\raggedright\arraybackslash}X'*n+r'@{}}\toprule')
            out.append(' & '.join(r'\textbf{'+inline(c)+'}' for c in rows[0])+r' \\ \midrule')
            for row in rows[1:]:out.append(' & '.join(inline(c) for c in row)+r' \\')
            out.append(r'\bottomrule\end{tabularx}\end{table}')
            caption=None;continue
        m=re.fullmatch(r'!\[(.*?)\]\((.*?)\)',s)
        if m:
            cap=re.sub(r'^Figure \d+\.\s*','',m[1])
            out.append(r'\begin{figure}[H]\centering\includegraphics[width=0.84\linewidth]{'+m[2]+r'}\caption{'+inline(cap)+r'}\end{figure}')
            i+=1;continue
        if refs:
            m=re.match(r'^\[(\d+)\]\s+(.*)',s)
            if not m:raise ValueError('Malformed reference: '+s)
            out.append(r'\bibitem{ref'+m[1]+'} '+inline(m[2]));i+=1;continue
        para=[s];i+=1
        while i<len(lines) and lines[i].strip() and not lines[i].startswith(('#','![','|')) and not re.match(r'^Table \d+\.\s',lines[i]):
            para.append(lines[i].strip());i+=1
        text=inline(' '.join(para))
        text=re.sub(r'\[(\d+)\]',lambda m:r'\cite{ref'+m[1]+'}',text)
        out.append(text+'\n')
    if refs:out.append(r'\end{thebibliography}')
    (folder/'article-body.tex').write_text('\n'.join(out)+'\n',encoding='utf-8')
    print('Synchronized:',folder/'article-body.tex')

if __name__=='__main__':convert(Path(sys.argv[1]).resolve())
