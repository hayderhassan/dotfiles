call plug#begin($VIMDATA . '/plugged')

Plug 'catppuccin/vim', { 'as': 'catppuccin' }
Plug 'dense-analysis/ale'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-fugitive'
Plug 'itchyny/lightline.vim'
Plug 'maximbaz/lightline-ale'
Plug 'airblade/vim-gitgutter'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'lambdalisue/fern.vim'

call plug#end()

if globpath(&runtimepath, 'colors/catppuccin_macchiato.vim') !=# ''
  colorscheme catppuccin_macchiato
endif

" Tabline styling (active = bold/bright, inactive = muted, separator = subtle)
highlight TabLineSel guifg=#cad3f5 guibg=#363a4f gui=bold ctermfg=white ctermbg=237 cterm=bold
highlight TabLine guifg=#6e738d guibg=#1e2030 gui=none ctermfg=243 ctermbg=234 cterm=none
highlight TabLineFill guifg=#494d64 guibg=#1e2030 gui=none ctermfg=239 ctermbg=234 cterm=none

" Use bat with catppuccin theme for fzf preview
let $BAT_THEME = 'Catppuccin Macchiato'

" fzf layout
let g:fzf_layout = { 'down': '~40%' }

source $VIMDIR/plugins/ale.vim
source $VIMDIR/plugins/lightline.vim
source $VIMDIR/plugins/gitgutter.vim
