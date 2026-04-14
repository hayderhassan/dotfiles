" -----------------------------
" General
" -----------------------------
nnoremap <silent> <Esc> :<C-u>nohlsearch<Bar>echo<CR>
nnoremap <silent> <C-q> :<C-u>quit<CR>

" -----------------------------
" Up/down at first/last line
" -----------------------------
nnoremap <silent> <expr> <Up> line('.') == 1 ? '0' : 'k'
nnoremap <silent> <expr> <Down> line('.') == line('$') ? '$' : 'j'
inoremap <silent> <expr> <Up> line('.') == 1 ? '<C-o>0' : '<Up>'
inoremap <silent> <expr> <Down> line('.') == line('$') ? '<C-o>$' : '<Down>'

" -----------------------------
" Buffers (tab/shift+tab, wrapping)
" -----------------------------
nnoremap <silent> <Tab> :<C-u>call <SID>NextBuffer()<CR>
nnoremap <silent> <S-Tab> :<C-u>call <SID>PrevBuffer()<CR>
nnoremap <silent> <Leader>x :<C-u>call <SID>CloseBuffer()<CR>

function! s:ListedBuffers()
  return filter(range(1, bufnr('$')), 'buflisted(v:val) && bufname(v:val) !=# "" && getbufvar(v:val, "&filetype") !=# "fern"')
endfunction

function! s:NextBuffer()
  if &filetype ==# 'fern' | return | endif
  let bufs = s:ListedBuffers()
  if len(bufs) <= 1 | return | endif
  let idx = index(bufs, bufnr('%'))
  let next = idx >= len(bufs) - 1 ? bufs[0] : bufs[idx + 1]
  execute 'buffer ' . next
endfunction

function! s:PrevBuffer()
  if &filetype ==# 'fern' | return | endif
  let bufs = s:ListedBuffers()
  if len(bufs) <= 1 | return | endif
  let idx = index(bufs, bufnr('%'))
  let prev = idx <= 0 ? bufs[-1] : bufs[idx - 1]
  execute 'buffer ' . prev
endfunction

function! s:CloseBuffer()
  if &filetype ==# 'fern' | return | endif
  let bufs = s:ListedBuffers()
  if len(bufs) <= 1
    enew
    return
  endif
  let l:buf = bufnr('%')
  call s:NextBuffer()
  execute 'bdelete ' . l:buf
endfunction

" -----------------------------
" File explorer (fern.vim)
" -----------------------------
let g:fern#default_hidden = 1
let g:fern#drawer_width = 30
let g:fern#disable_default_mappings = 1

nnoremap <silent> <Leader>e :<C-u>Fern . -drawer -toggle -reveal=%<CR>

augroup FernMappings
  autocmd!
  autocmd FileType fern call s:SetupFernMappings()
  autocmd FileType fern setlocal nobuflisted
augroup END

function! s:SetupFernMappings()
  nmap <buffer><silent> <Esc> :<C-u>Fern . -drawer -toggle<CR>
  nmap <buffer><silent> <CR> <Plug>(fern-action-open)
  nmap <buffer><silent> <Tab> <Plug>(fern-action-open:select)
  nmap <buffer><silent> f <Plug>(fern-action-new-path)
  nmap <buffer><silent> r <Plug>(fern-action-rename)
  nmap <buffer><silent> d <Plug>(fern-action-remove)
  nmap <buffer><silent> x <Plug>(fern-action-collapse)
  nmap <buffer><silent> R <Plug>(fern-action-reload:all)
  nmap <buffer><silent> h <Plug>(fern-action-collapse)
  nmap <buffer><silent> l <Plug>(fern-action-expand)
endfunction

" -----------------------------
" Save unnamed buffer (prompt for name)
" -----------------------------
nnoremap <silent> <C-s> :<C-u>call <SID>SmartSave()<CR>

function! s:SmartSave()
  if expand('%') ==# ''
    let l:name = input('Save as: ', getcwd() . '/', 'file')
    if l:name ==# '' | return | endif
    let l:parent = fnamemodify(l:name, ':h')
    if !isdirectory(l:parent)
      call mkdir(l:parent, 'p')
    endif
    execute 'saveas ' . fnameescape(l:name)
  else
    write
  endif
endfunction

" -----------------------------
" Fuzzy finder (fzf)
" -----------------------------
nnoremap <silent> <Leader>f :<C-u>Files<CR>
nnoremap <silent> <Leader>b :<C-u>Buffers<CR>
nnoremap <silent> <Leader>g :<C-u>Rg<CR>
nnoremap <silent> <Leader>h :<C-u>History<CR>

let g:fzf_buffers_jump = 1

" -----------------------------
" Splits (wrapping navigation)
" -----------------------------
nnoremap <silent> <Leader>\| :<C-u>vsplit<CR>
nnoremap <silent> <Leader>- :<C-u>split<CR>

nnoremap <silent> <C-h> :<C-u>call <SID>WrapSplitNav('h')<CR>
nnoremap <silent> <C-j> :<C-u>call <SID>WrapSplitNav('j')<CR>
nnoremap <silent> <C-k> :<C-u>call <SID>WrapSplitNav('k')<CR>
nnoremap <silent> <C-l> :<C-u>call <SID>WrapSplitNav('l')<CR>

function! s:WrapSplitNav(dir)
  let l:prev = winnr()
  execute 'wincmd ' . a:dir
  if winnr() == l:prev
    if a:dir ==# 'h'
      execute winnr('$') . 'wincmd w'
    elseif a:dir ==# 'l'
      1wincmd w
    elseif a:dir ==# 'k'
      execute winnr('$') . 'wincmd w'
    elseif a:dir ==# 'j'
      1wincmd w
    endif
  endif
endfunction

" -----------------------------
" Toggle relative numbers
" -----------------------------
nnoremap <silent> <Leader>n :<C-u>set relativenumber!<CR>

" -----------------------------
" Auto-open explorer when vim opens in a non-empty directory
" -----------------------------
augroup VimStartup
  autocmd!
  autocmd VimEnter * call s:StartupExplorer()
  autocmd StdinReadPre * let s:std_in = 1
augroup END

function! s:StartupExplorer()
  if exists('s:std_in') || argc() > 0 | return | endif

  let l:files = glob(getcwd() . '/*', 0, 1) + glob(getcwd() . '/.*', 0, 1)
  call filter(l:files, 'fnamemodify(v:val, ":t") !=# "." && fnamemodify(v:val, ":t") !=# ".."')
  if len(l:files) > 0
    call timer_start(0, {-> execute('Fern . -drawer')})
  endif
endfunction
