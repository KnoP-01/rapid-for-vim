" ABB Rapid Command file type detection for Vim
" Language: ABB Rapid Command
" Maintainer: Patrick Meiser-Knosowski <knosowski@graeffrobotics.de>
" Version: 2.2.7
" Last Change: 02. Jan 2027
" Credits:
"

let s:keepcpo = &cpo
set cpo&vim

" These extensions are always RAPID, no need for further checks
au! BufNewFile,BufRead *.modx\c,*.sysx\c setf rapid

" Remove Vim's default autocmds. au! only removes autocmds with the very same
" pattern, so *.ext\c would not remove *.ext, *.Ext or *.EXT.
au! BufNewFile,BufRead *.prg,*.Prg,*.PRG
au! BufNewFile,BufRead *.mod,*.Mod,*.MOD
au! BufNewFile,BufRead *.sys,*.Sys,*.SYS
au! BufNewFile,BufRead *.cfg,*.Cfg,*.CFG


" No augroup! see :h ftdetect
au! BufNewFile *.prg\c
      \  setf rapid
au! BufRead *.prg\c
      \  if s:IsRapid()
      \|   setf rapid
      \| elseif exists("g:filetype_prg")
      \|   exe "setf " . g:filetype_prg
      \| else
      \|   setf clipper
      \| endif
au! BufNewFile *.mod\c
      \  setf rapid
au! BufRead *.mod\c
      \  if expand("<afile>:t") ==# 'go.mod' && !search('\c^\s*endmodule\>','cnw')
      \|   setf gomod
      \| elseif s:IsRapid()
      \|   setf rapid
      \| elseif exists("g:filetype_mod")
      \|   exe "setf " . g:filetype_mod
      \| elseif s:IsLProlog()
      \|   setf lprolog
      \| elseif getline(nextnonblank(1)) =~ '\<MODULE\s\+\w\+\s*\%(\[.*]\s*\)\=;\|^\s*(\*'
      \|   setf modula2
      \| else
      \|   setf modsim3
      \| endif
au! BufNewFile *.sys\c
      \  setf rapid 
au! BufRead *.sys\c
      \  if s:IsRapid()
      \|   setf rapid 
      \| elseif exists("g:filetype_sys")
      \|   exe "setf " . g:filetype_sys
      \| else 
      \|   setf dosbatch 
      \| endif
au! BufNewFile *.cfg\c
      \  setf rapid
au! BufRead *.cfg\c
      \  if s:IsRapid("cfg")
      \|   call <SID>RapidSetfAndCorrEOL() 
      \| elseif exists("g:filetype_cfg")
      \|   exe "setf " . g:filetype_cfg
      \| else 
      \|   setf cfg 
      \| endif

if !exists("*<SID>RapidSetfAndCorrEOL()")

  function <SID>RapidSetfAndCorrEOL() abort
    setf rapid
    if get(g:,'rapidAutoCorrCfgLineEnd',1)
      silent! %s/\r//e
      normal ``
    endif
  endfunction

  " Returns true if file content looks like RAPID
  function s:IsRapid(sChkExt = "") abort
    if a:sChkExt == "cfg"
      return getline(1) =~? '\v^%(EIO|MMC|MOC|PROC|SIO|SYS):CFG'
    endif
    " called from FTmod, FTprg or FTsys
    return getline(nextnonblank(1)) =~? '\v^\s*%(\%{3}|module\s+\k+\s*%(\(|\!|$))'
  endfunction

  " Returns true if file content looks like LambdaProlog
  function s:IsLProlog() abort
    " skip apparent comments and blank lines, what looks like 
    " LambdaProlog comment may be RAPID header
    let l = nextnonblank(1)
    while l > 0 && l < line('$') && getline(l) =~ '^\s*%' " LambdaProlog comment
      let l = nextnonblank(l + 1)
    endwhile
    " this pattern must not catch a go.mod file
    return getline(l) =~ '\<module\s\+\w\+\s*\.\s*\(%\|$\)'
  endfunction

endif

let &cpo = s:keepcpo
unlet s:keepcpo

" vim:sw=2 sts=2 et
