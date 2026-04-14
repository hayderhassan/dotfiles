set nocompatible

let mapleader = ' '

if !exists('g:use_icons')
  let g:use_icons = exists('$USE_NERD_FONT') && $USE_NERD_FONT ==# '1'
endif

filetype plugin indent on
syntax on

" -----------------------------
" Display
" -----------------------------
set number
set relativenumber
set cursorline
set cursorlineopt=both
set colorcolumn=120
set signcolumn=yes
set termguicolors
set showmatch
set noshowmode
set laststatus=2
set showtabline=2
set scrolloff=8
set sidescrolloff=8

" -----------------------------
" Search
" -----------------------------
set ignorecase
set smartcase
set incsearch
set hlsearch

" -----------------------------
" Indentation
" -----------------------------
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set smarttab
set shiftround
set autoindent

" -----------------------------
" Buffers & files
" -----------------------------
set hidden
set autoread
set fileformat=unix
set encoding=utf-8
set backspace=indent,eol,start
set nobackup
set nowritebackup

" -----------------------------
" Splits
" -----------------------------
set splitbelow
set splitright

" -----------------------------
" Wrapping & motion
" -----------------------------
set whichwrap+=<,>,[,]

" -----------------------------
" Command line
" -----------------------------
set wildmenu
set wildmode=longest:full,full

" -----------------------------
" Timing
" -----------------------------
set timeoutlen=500
set ttimeoutlen=0
set updatetime=300

" -----------------------------
" Undo
" -----------------------------
let &undodir = $VIMDATA . '/undo'
if !isdirectory(&undodir)
  call mkdir(&undodir, 'p')
endif
set undofile

" -----------------------------
" Mouse
" -----------------------------
set noerrorbells
set virtualedit+=block

" -----------------------------
" Swap files
" -----------------------------
let &directory = $VIMDATA . '/swap//'
if !isdirectory(&directory)
  call mkdir(&directory, 'p')
endif

" -----------------------------
" File explorer
" -----------------------------
" Disable netrw (using fern.vim instead)
let g:loaded_netrw = 1
let g:loaded_netrwPlugin = 1
