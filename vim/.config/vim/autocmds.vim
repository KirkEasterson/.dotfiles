" enable spellcheck for reasonably sized files
autocmd BufReadPost,BufNewFile * if line('$') < 10000 | setlocal spell | endif

" remove trailing whitespace
autocmd BufWritePre * if line('$') <= 10000 | :%s/\s\+$//e | endif

" automatically open quickfix list
augroup quickfix
  autocmd!
  autocmd QuickFixCmdPost [^l]* cwindow
  autocmd QuickFixCmdPost l* lwindow
augroup END

augroup ClearJumpsOnStart
  autocmd!
  autocmd VimEnter * clearjumps
augroup END

" keep the statusline mode label up to date
autocmd ModeChanged * let g:mode_label = get(g:currentmode, mode(), mode())
