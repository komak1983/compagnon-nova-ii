#include "dsp56kEmu/assembler.h"
#include "dsp56kEmu/disasm.h"
#include "dsp56kEmu/opcodes.h"
#include <cstdio>
#include <string>
#include <iostream>
using namespace dsp56k;
int main(int c,char**v){Assembler as;Opcodes op;Disassembler d(op);std::string l;int n=0;bool bad=false;while(std::getline(std::cin,l)){auto k=l.find(';');if(k!=std::string::npos)l=l.substr(0,k);while(!l.empty()&&isspace(l.back()))l.pop_back();if(l.empty())continue;unsigned ja;unsigned jb=0;int q=sscanf(l.c_str(),"=%x %x",&ja,&jb);if(q>=1){std::string t;d.disassemble(t,ja,jb,0,0,0);printf(q>1?"%06x %06x":"%06x ",ja,jb);printf(" ; %s   <- %s\n",t.c_str(),l.c_str());n++;continue;}if(sscanf(l.c_str(),"jmp >$%x",&ja)==1){printf("%06x  ; jmp <- %s\n",0x0c0000|ja,l.c_str());n++;continue;}if(sscanf(l.c_str(),"jeq >$%x",&ja)==1){printf("%06x  ; jeq <- %s\n",0x0ea000|ja,l.c_str());n++;continue;}auto r=as.assemble(l.c_str());if(!r.success()){fprintf(stderr,"?? %s\n",l.c_str());bad=true;continue;}std::string t;d.disassemble(t,r.word[0],r.wordCount>1?r.word[1]:0,0,0,0);for(int i=0;i<(int)r.wordCount;i++)printf("%06x ",r.word[i]);printf(" ; %s   <- %s\n",t.c_str(),l.c_str());n+=r.wordCount;}printf("%d mots\n",n);return bad;}
