function! LightlineGitStatus()
  let branch = ''

  if exists('*FugitiveHead')
    let branch = FugitiveHead()
  endif

  if branch ==# ''
    return ''
  endif

  let hunk = ''
  if exists('*GitGutterGetHunkSummary')
    let [a, m, r] = GitGutterGetHunkSummary()
    let parts = []
    if a > 0 | call add(parts, '+' . a) | endif
    if m > 0 | call add(parts, '~' . m) | endif
    if r > 0 | call add(parts, '-' . r) | endif
    if len(parts) > 0
      let hunk = ' (' . join(parts, ' ') . ')'
    endif
  endif

  if get(g:, 'use_icons', 0)
    return ' ' . branch . hunk
  endif

  return 'git:' . branch . hunk
endfunction

function! LightlineFilename()
  let filename = expand('%:t')

  if filename ==# ''
    let filename = '[No Name]'
  endif

  if !&modifiable || &readonly
    let filename .= ' !'
  endif

  if &modified
    let filename .= ' *'
  endif

  return filename
endfunction

function! LightlineLineInfo()
  let lnum = line('.')
  let coln = col('.')
  let total = line('$')

  if total <= 0
    return ''
  endif

  return printf('%d:%d (%d%%)', lnum, coln, (lnum * 100) / total)
endfunction

" -----------------------------
" Buffer tabline (custom, replaces lightline tabline)
" -----------------------------
set tabline=%!BuildTabline()

function! BuildTabline()
  let bufs = filter(range(1, bufnr('$')), 'buflisted(v:val) && bufname(v:val) !=# ""')
  let current = bufnr('%')
  let s = ''
  let i = 0

  for b in bufs
    let name = fnamemodify(bufname(b), ':t')
    let modified = getbufvar(b, '&modified') ? ' *' : ''

    if b == current
      let s .= '%#TabLineSel#'
    else
      let s .= '%#TabLine#'
    endif

    let s .= ' ' . name . modified . ' '

    " Separator between tabs
    if i < len(bufs) - 1
      let s .= '%#TabLineFill#│'
    endif

    let i += 1
  endfor

  " Fill the rest
  let s .= '%#TabLineFill#'
  return s
endfunction

let g:lightline = {
\ 'colorscheme': 'catppuccin_macchiato',
\ 'enable': { 'tabline': 0 },
\ 'active': {
\   'left': [
\     [ 'mode', 'paste', 'filename' ],
\     [ 'linter_checking', 'linter_errors', 'linter_warnings' ]
\   ],
\   'right': [
\     [ 'lineinfo' ],
\     [ 'filetype' ],
\     [ 'gitstatus' ]
\   ]
\ },
\ 'component_function': {
\   'gitstatus': 'LightlineGitStatus',
\   'filename': 'LightlineFilename',
\   'lineinfo': 'LightlineLineInfo'
\ },
\ 'component_expand': {
\   'linter_checking': 'lightline#ale#checking',
\   'linter_warnings': 'lightline#ale#warnings',
\   'linter_errors': 'lightline#ale#errors'
\ },
\ 'component_type': {
\   'linter_checking': 'right',
\   'linter_warnings': 'warning',
\   'linter_errors': 'error'
\ }
\}

if g:use_icons
  let g:lightline#ale#indicator_checking = ' '
  let g:lightline#ale#indicator_warnings = ' '
  let g:lightline#ale#indicator_errors = ' '
  let g:lightline.separator = { 'left': '', 'right': '' }
  let g:lightline.subseparator = { 'left': '', 'right': '' }
else
  let g:lightline#ale#indicator_checking = '...'
  let g:lightline#ale#indicator_warnings = 'W:'
  let g:lightline#ale#indicator_errors = 'E:'
endif

" Refresh tabline when switching/modifying buffers
augroup TablineRefresh
  autocmd!
  autocmd BufEnter,BufDelete,BufWipeout,BufWritePost,TextChanged,TextChangedI * redrawtabline
augroup END
