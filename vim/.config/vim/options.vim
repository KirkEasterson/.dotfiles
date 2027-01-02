"""""""""" OPTIONS
let mapleader=" " " leader is space
let g:mapleader = "\<Space>"

" non-vi compatibility
set nocompatible

set path+=** " recursive searching by default

set timeoutlen=500
set ttimeoutlen=0

set runtimepath^=$XDG_CONFIG_HOME/vim
set runtimepath+=$XDG_DATA_HOME/vim
set runtimepath+=$XDG_CONFIG_HOME/vim/after

set packpath^=$XDG_DATA_HOME/vim,$XDG_CONFIG_HOME/vim
set packpath+=$XDG_CONFIG_HOME/vim/after,$XDG_DATA_HOME/vim/after

let g:netrw_home = $XDG_DATA_HOME."/vim"
let g:spell_dir = expand($XDG_DATA_HOME.'/vim/spell')
if !isdirectory(g:spell_dir)
    call mkdir(g:spell_dir, 'p')
endif

set backupdir=$XDG_STATE_HOME/vim/backup | call mkdir(&backupdir, 'p')
set directory=$XDG_STATE_HOME/vim/swap   | call mkdir(&directory, 'p')
set undodir=$XDG_STATE_HOME/vim/undo     | call mkdir(&undodir,   'p')
set viewdir=$XDG_STATE_HOME/vim/view     | call mkdir(&viewdir,   'p')

" persistent undos
set undofile

if !has('nvim') | set viminfofile=$XDG_STATE_HOME/vim/viminfo | endif

set updatetime=400

set completeopt=menu,menuone,noselect,fuzzy
set wildmenu " visual autocomplete for command menu
set number relativenumber " turn hybrid line numbers on
set cursorline " highlight current line
set termguicolors
set confirm

set incsearch " highlight matches as you type
set nohlsearch " turn off search highlight

set autoindent " new lines inherit the indentation of previous lines.
set nowrap " don't wrap lines
set linebreak " avoid wrapping a line in the middle of a word

set synmaxcol=300 " don't syntax-parse long lines
set noshowmatch " don't highlight matching [{()}]

set scrolloff=4 " scroll when x away from edge
set signcolumn=yes " column for linting
set colorcolumn=80 " 80col limit

set lazyredraw " faster macros
set noswapfile " disable swap files
set sessionoptions=buffers,curdir,folds,globals,help,localoptions,options,tabpages,terminal,winpos,winsize,

set nospell
set spelllang=en_us,nb,sv
set spellfile=$XDG_DATA_HOME/vim/spell/custom.utf-8.add

set autoread " sync buffers automatically

set tabstop=4 " number of visual spaces per TAB
set softtabstop=4 " number of spaces in tab when editing
set shiftwidth=4 " number of spaces when indenting with <>
filetype plugin indent on

set shortmess+=IWsA

let g:highlightedyank_highlight_duration = 100

set mouse=a " enable mouse for scrolling and resizing
set exrc " use local vimrc, if it exists

set splitright " splits open to the right
set splitbelow " splits open below
set splitkeep=cursor " keep cursorline on split resizing

" use rg for grep
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case\ --hidden
  set grepformat=%f:%l:%c:%m
endif

" netrw options
let g:netrw_liststyle = 3 " tree view
let g:netrw_banner = 0 " hide the top banner
let g:netrw_winsize = 25 " fix the left split width
let g:netrw_browse_split = 0 " open files in the previous window
let g:netrw_altfile = 1 " keep the alternate file correct
let g:netrw_preview = 1
