let g:session_dir = expand('$XDG_DATA_HOME/vim/sessions')
if !isdirectory(g:session_dir)
    call mkdir(g:session_dir, 'p')
endif

function! s:GetSessionFile()
  let cwd = getcwd()
  let safe_name = substitute(cwd, '[/\\]', '__', 'g')
  return g:session_dir . '/' . safe_name . '.vim'
endfunction

function! s:LoadSessionFunc()
  let l:session_file = s:GetSessionFile()
  if filereadable(l:session_file)
    execute 'source ' . l:session_file
  endif
endfunction

function! s:SaveSessionFunc()
  execute 'mksession! ' . s:GetSessionFile()
endfunction

let s:session_deleted = 0
function! s:DeleteSessionFunc()
  let l:session_file = s:GetSessionFile()
  if filereadable(l:session_file)
    if delete(l:session_file) == 0
      let s:session_deleted = 1
    endif
  endif
endfunction

command! SaveSession call s:SaveSessionFunc()
command! LoadSession call s:LoadSessionFunc()
command! DeleteSession call s:DeleteSessionFunc()

augroup SessionManagement
  autocmd!
  autocmd VimEnter * if argc() == 0 | execute 'LoadSession' | endif
  autocmd VimLeavePre * if s:session_deleted == 0 | execute 'SaveSession' | endif
augroup END
