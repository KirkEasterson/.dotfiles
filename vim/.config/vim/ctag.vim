" goto definition (ctag under cursor)
nnoremap <silent> gd :silent! execute "normal! \<lt>C-]>"<CR>

" Go to tag choice list / implementation-like picker (like Neovim's gi or gr)
nnoremap gi g]
nnoremap gr :tselect <C-R><C-W><CR>

" toggle ptag preview
nnoremap <silent> K :if len(filter(range(1, winnr('$')), 'getwinvar(v:val, "&previewwindow")')) \| pclose \| else \| execute "ptag " . expand("<cword>") \| endif<CR>

set tags=./tags;,tags; " set tags file
if executable('ctags')
  command! MakeTags !ctags -R .
  " augroup ctags_auto_update
  "   autocmd!
  "   autocmd BufWritePost * silent! ! ctags -R &
  " augroup END
endif
