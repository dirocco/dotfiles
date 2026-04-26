set nocompatible
set shiftwidth=4
set tabstop=4
set softtabstop=4
set expandtab
set tw=120  "textwidth for gqap

set formatoptions=tcqro2
set showmatch
set autoindent
set cindent
set smartindent

set ml
set modelines=5

set noswapfile

set comments=sl:/*,mb:*,elx:*/  " set comment autoformatting.

set bs=2                " allow backspacing over everything in insert mode
"set vb

filetype plugin on  " for NERD commenter

set title
set titleold=""

if &term == "tmux-256color"
autocmd BufReadPost,FileReadPost,BufNewFile,TabEnter * call system("tmux rename-window " . expand("%:t"))
autocmd VimLeave * call system("tmux setw automatic-rename")
highlight Search ctermbg=yellow ctermfg=black
endif

set hlsearch

"set background=dark
"colorscheme desert
"colorscheme delek
syntax on

"Strike coding standards
" don’t indent scope declarations (public:, private:, etc…)
set cino+=g0
" don’t indent case statements
set cino+=:0
" No leading indent within namespaces
set cino+=N-s

"handle annoying uppercase commands
:command W w
:command Q q
:command Wq wq
:command WQ wq
:command Qa qa
:command QA qa

nnoremap q: <nop>
nnoremap Q <nop>

"set cul
hi CursorLine term=none cterm=none ctermbg=0


" enable statusline
" %F = full path, %t = filename %r = readonly? %m = modified? 
" %= right align %l = row #, %c = col #
set laststatus=2
"set statusline=%F%r%m%=%l
set statusline=%=\ %m\ %4l\ %3c
:highlight StatusLine        term=NONE cterm=NONE ctermbg=NONE ctermfg=3


" comment autoformatting
" autoformat text, comments.  Indent return, overwrite. Allow gq. Indent 2 line
set formatoptions+=tcroq2
set comments=s:/*,mb:\ *,elx:\ */


"highlight whitespace
set list listchars=tab:·\ ,trail:·
"turn ^M chars almost invisible
":hi SpecialKey ctermfg=darkgray

" F8 cory mode
function! CoryToggle()
    if &sw ==? 4
        set tabstop=2
        set softtabstop=2
        set shiftwidth=2
        set expandtab
        echo "cory mode on"
    else
        set tabstop=4
        set softtabstop=4
        set shiftwidth=4
        set expandtab
        echo "cory mode off"
    endif
endfunction
nmap <F8> :call CoryToggle()<cr>
imap <F8> :call CoryToggle()<cr>

" F7 Paste mode
nnoremap \tp :set invpaste paste?<CR>

nmap <F7> \tp
imap <F7> <C-O>\tp
set pastetoggle=<F7>

" F6 expandtab toggle
function! TabToggle()
    if &expandtab
        set noexpandtab
        echo "using tabs"
    else
        set expandtab 
        echo "using spaces"
    endif
endfunction
imap <F6> <C-O>:call TabToggle()<cr>
nmap <F6> :call TabToggle()<cr>

" F5 Remove trailing whitespace & whitespace markers from selection
function! s:FixWhitespace(line1,line2)
    let l:save_cursor = getpos(".")
    silent! execute ':' . a:line1 . ',' . a:line2 . 's/\s\+$//'
    silent! execute ":" . a:line1 . ',' . a:line2 . 's/·//g'
    call setpos('.', l:save_cursor)
endfunction
command! -range=% FixWhitespace call <SID>FixWhitespace(<line1>,<line2>)
vmap <silent> <F5> :FixWhitespace<cr>

" F2/F3 prev/next tab 
nmap <silent> <F2> :tabp<cr>
nmap <silent> <F3> :tabn<cr>

:highlight TabLineSel ctermfg=gray ctermbg=darkgray
:highlight TabLine ctermfg=lightgreen ctermbg=darkgray
:highlight TabLineFill ctermfg=darkgrey ctermbg=darkgreen

nmap <silent> <F1> <nop>

" prevent ctrl-w from messing things up in insert mode
imap <c-w> <C-O> <nop>

" Macinpaste mode (with F13 key)
nmap <ESC>[25~ \tp
imap <ESC>[25~ <C-O>\tp
set pastetoggle=<ESC>[25~

" ctags
let Tlist_Ctags_Cmd = 'ctags'
let Tlist_Auto_Open = 0
let Tlist_GainFocus_On_ToggleOpen = 1

nnoremap <silent> <F12> :Tlist<CR>
nnoremap <silent> <F11> :TlistSync<CR>

"ctags search paths
set tags=./tags;/

" space bar scrolls one page at a time
"nmap <Space> <PageDown>

" When editing a file, always jump to the last known cursor position.
if has("autocmd")
  au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
endif

" DetectIndent settings
"let g:detectindent_max_lines_to_analyse=1024
"let g:detectindent_preferred_expandtab=1
"let g:detectindent_preferred_indent=4
"autocmd BufReadPost * :DetectIndent

" for Makefiles
autocmd BufEnter ?akefile* set noet ts=8 sw=8 nocindent
autocmd BufRead,BufNewFile *.jl :set filetype=julia

" for Python
autocmd BufNewFile,BufRead *.py
\ set tabstop=4
\ softtabstop=4
\ shiftwidth=4
\ smarttab
\ expandtab
\ nocindent


" Show the currect function name.
fun! ShowFuncName() 
  let lnum = line(".") 
  let col = col(".") 
  "echohl ModeMsg 
  "echo getline(search("^[^ \t#/]\\{2}.*[^:]\s*$", 'bW')) 
  "echohl None 
  let r = getline(search("^[^ \t#/]\\{2}.*[^:]\s*$", 'bW')) 
  call search("\\%" . lnum . "l" . "\\%" . col . "c") 
  return printf("%.80s", r)
  "return r
endfun 
map <ESC>[26~ :call ShowFuncName() <CR> 

"let &colorcolumn=join(range(81,999),",")
"highlight ColorColumn ctermbg=235 guibg=#2c2d27
"let &colorcolumn="80,".join(range(120,999),",")

highlight colorcolumn ctermbg=0
hi StatusLine ctermfg=3 ctermbg=darkgrey
"set statusline=%=%{ShowFuncName()}%=\ %4l\ %3c%m

" C/C++ column count highlight, function in status line
autocmd BufNewFile,BufRead *.cpp,*.cc,*.c,*.h,*.hpp 
\ set colorcolumn=80,120
\ statusline=%=%{ShowFuncName()}%=\ %m\ %4l\ %3c

" fwl javascript
autocmd BufNewFile,BufRead *.ts,*.js set colorcolumn=120 ts=2 sw=2 expandtab
autocmd BufNewFile,BufRead *.ts,*.js setlocal equalprg=js-beautify\ -s2\ -w120\ --stdin

" Mac Keys
"map <ESC>[H <Home>
"imap <ESC>[H <Home>
"map <ESC>[F <End>
"imap <ESC>[F <End>


" Thinkpad bullshit

inoremap <PageUp> <Nop>
inoremap <PageDown> <Nop>
"
set <C-Left>=[1;5D
set <C-Right>=[1;5C
"set <C-Up>=[1;5A
"set <C-Down>=[1;5B
"
map <C-Left> <Home>
map <C-Right> <End>
map <C-Up> <PageUp>
map <C-Down> <PageDown>
imap <C-Left> <Home>
imap <C-Right> <End>
imap <C-Up> <PageUp>
imap <C-Down> <PageDown>

map [1;5B <PageDown>
map [1;5A <PageUp>
imap [1;5B <PageDown>
imap [1;5A <PageUp>


"imap <XF86Wakeup> <PageUp> <PageUp>

