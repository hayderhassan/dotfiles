let g:gitgutter_enabled = 1
let g:gitgutter_map_keys = 0
let g:gitgutter_signs = 1
let g:gitgutter_highlight_lines = 0
let g:gitgutter_highlight_linenrs = 0
let g:gitgutter_terminal_reports_focus = 1
let g:gitgutter_set_sign_backgrounds = 0
let g:gitgutter_sign_priority = 10

if get(g:, 'use_icons', 0)
  let g:gitgutter_sign_added = '│'
  let g:gitgutter_sign_modified = '│'
  let g:gitgutter_sign_removed = '_'
  let g:gitgutter_sign_removed_first_line = '‾'
  let g:gitgutter_sign_modified_removed = '~'
else
  let g:gitgutter_sign_added = '+'
  let g:gitgutter_sign_modified = '~'
  let g:gitgutter_sign_removed = '-'
  let g:gitgutter_sign_removed_first_line = '^'
  let g:gitgutter_sign_modified_removed = '≃'
endif
