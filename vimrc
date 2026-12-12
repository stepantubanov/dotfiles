" ----------------------------------------------------------------------------
" Misc Editor
" ----------------------------------------------------------------------------

set nocompatible
set nobackup
set noswapfile
filetype indent plugin on

" All autocmds below go into this group, so re-sourcing the vimrc
" replaces them instead of adding duplicates.
augroup vimrc
  autocmd!
augroup END

autocmd vimrc FileType cpp setlocal matchpairs+=<:>

set timeout timeoutlen=1000 ttimeoutlen=100

" open split to the bottom and to the right
set splitbelow
set splitright

" merge sign column (lint/build messages) with number column
set signcolumn=number

" ----------------------------------------------------------------------------
"  Text Formatting
" ----------------------------------------------------------------------------

set nofoldenable
set autoindent             " automatic indent new lines
set nowrap                 " do not wrap lines
set softtabstop=2          " yep, two
set shiftwidth=2           " ..
set tabstop=4
set expandtab              " expand tabs to spaces
set nosmarttab             " fuck tabs
set formatoptions+=n       " support for numbered/bullet lists
set textwidth=80           " wrap at 80 chars by default
set virtualedit=block      " allow virtual edit in visual block ..

" ----------------------------------------------------------------------------
" Editing
" ----------------------------------------------------------------------------

" lead with ,
let mapleader = ","

" Next/prev match for "f" or "t" motions
nnoremap - ,
nnoremap = ;

" Don't use arrows
map <up> <nop>
map <down> <nop>
map <left> <nop>
map <right> <nop>

" Use ; instead of : to type commands
nnoremap ; :
vnoremap ; :

nnoremap <leader>c :bd<cr>

" Quicker window movement
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-h> <C-w>h
nnoremap <C-l> <C-w>l

" Hide search highlighting
nnoremap <silent> <leader>. :nohlsearch<cr>

" Quickly jump between last two files
nnoremap <leader><leader> <C-^>

" Percent-percent expands to directory path
cnoremap %% <C-R>=expand('%:h').'/'<cr>

" ----------------------------------------------------------------------------
"  UI
" ----------------------------------------------------------------------------

set ruler                  " show the cursor position all the time
set noshowcmd              " don't display incomplete commands
set lazyredraw
set number                 " line numbers
set wildmenu               " turn on wild menu
set wildmode=list:longest,full
set ch=2                   " command line height
set backspace=2            " allow backspacing over everything in insert mode
set whichwrap+=<,>,h,l,[,] " backspace and cursor keys wrap to
set report=0               " tell us about changes
set nostartofline          " don't jump to the start of line when scrolling

set nocursorline
set noshowmatch            " do not jump to the matching pair when typing
set incsearch              " do incremental searching
set hlsearch               " highlight search results. Turn off highlighting with <leader>.
set laststatus=2           " always show the status line
set ignorecase             " ignore case when searching
set t_Co=256
set statusline=%f\ %m%y%=%c,%l/%L\ %P

syntax enable
set ttyfast
set synmaxcol=200

" show some special characters
set list listchars=tab:\ \ ,trail:·,nbsp:_,extends:»,precedes:«

" ----------------------------------------------------------------------------
" Configuring Vim
" ----------------------------------------------------------------------------

" Quickly open and reload .vimrc
nnoremap <silent> <leader>ev :e $MYVIMRC<cr>
nnoremap <silent> <leader>sv :so $MYVIMRC<cr>


" ----------------------------------------------------------------------------
" Custom Editing Scripts
" ----------------------------------------------------------------------------

" MULTIPURPOSE TAB KEY
" Indent if we're at the beginning of a line. Else, do completion. (grb)
function! InsertTabWrapper()
  let col = col('.') - 1
  if !col || getline('.')[col - 1] !~ '\k'
    return "\<tab>"
  else
    return "\<c-p>"
  endif
endfunction
inoremap <tab> <c-r>=InsertTabWrapper()<cr>
inoremap <s-tab> <c-n>

" REMOVE FILE

function! RemoveFile()
  call delete(expand('%'))
  :bdelete
endfunction
nnoremap <leader>d :call RemoveFile()<cr>

" GO TO NEXT/PREV INDENT BLOCK
" (goes to the next equally or less indented block)
function! GoToNextIndentBlock()
  let current_line = line('.')
  let last_line = line('$')

  let target_indent = indent(current_line)
  let skip_second_loop = 0

  if target_indent == 0
    let skip_second_loop = 1
    let target_indent = 1
    let current_line = nextnonblank(current_line + 1)
  endif

  " Skip lines with the same or more indentation
  while (current_line != 0) && (current_line < last_line) && (target_indent <= indent(current_line))
    let current_line = nextnonblank(current_line + 1)
  endwhile

  if skip_second_loop == 0
    " Now go find first line with less indentation
    while (current_line != 0) && (current_line < last_line) && (target_indent > indent(current_line))
      let current_line = nextnonblank(current_line + 1)
    endwhile
  endif

  if current_line == 0
    let current_line = last_line
  endif

  call cursor(current_line, 0)
  execute 'normal zz'
endfunction
map gi :call GoToNextIndentBlock()<cr>

function! GoToPrevIndentBlock()
  let current_line = line('.')

  let target_indent = indent(current_line)
  let skip_second_loop = 0

  if target_indent == 0
    let skip_second_loop = 1
    let target_indent = 1
    let current_line = prevnonblank(current_line - 1)
  endif

  " Skip lines with the same or more indentation
  while (current_line > 1) && (target_indent <= indent(current_line))
    let current_line = prevnonblank(current_line - 1)
  endwhile

  if skip_second_loop == 0
    " Now go find first line with less indentation
    while (current_line > 1) && (target_indent > indent(current_line))
      let current_line = prevnonblank(current_line - 1)
    endwhile
  endif

  if current_line == 0
    let current_line = 1
  endif

  call cursor(current_line, 0)
  execute 'normal zz'
endfunction
map gI :call GoToPrevIndentBlock()<cr>

" ----------------------------------------------------------------------------
" Plugins
" ----------------------------------------------------------------------------

call plug#begin('~/.vim/plugged')

Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'preservim/nerdtree'
Plug 'junegunn/vim-easy-align'
Plug 'vim-airline/vim-airline'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-endwise'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-surround'
Plug 'pangloss/vim-javascript'
Plug 'michaeljsmith/vim-indent-object'
Plug 'godlygeek/tabular'
Plug 'preservim/vim-markdown'
Plug 'vim-ruby/vim-ruby'
Plug 'slim-template/vim-slim'
Plug 'rust-lang/rust.vim'
Plug 'Luxed/ayu-vim'

call plug#end()

" ----------------------------------------------------------------------------
" Configure Plugins
" ----------------------------------------------------------------------------

" NERDTree

nnoremap <silent> <c-n> :NERDTreeToggle<CR>

let NERDTreeMinimalUI = 1
let g:NERDTreeWinSize = 30
let NERDTreeIgnore=['\.sock$', '\.rdb$']

" FZF

nnoremap <silent> <leader>t :FZF<CR>
nnoremap <silent> <leader>b :Buffers<CR>
let g:fzf_layout = { 'down': '~20%' }
let $FZF_DEFAULT_OPTS = '--color fg+:reverse,hl:3,hl+:3:reverse'

" FZF hide terminal buffer statusline
autocmd vimrc FileType fzf set laststatus=0 noshowmode noruler
  \| autocmd BufLeave <buffer> set laststatus=2 showmode ruler

" Color

" Highlight overrides, re-applied whenever the colorscheme is (re)loaded.
function! s:ColorOverrides()
  " Markdown: do not highlight code snippets
  hi! link mkdCode Comment

  " The colors below are picked for ayu mirage; skip them on light background.
  if &background !=# 'dark'
    return
  endif

  " Rust
  hi rustFuncName guifg=#FFD57F cterm=bold
  hi rustSelf ctermfg=11 guifg=#FFAE57 cterm=bold,italic
  hi rustAwait term=italic cterm=bold,italic ctermfg=13 gui=italic guifg=#D4BFFF

  " Python
  hi pythonFunction guifg=#FFD57F cterm=bold
  hi pythonClass guifg=#FFC44C cterm=bold
  hi pythonDecoratorName guifg=#FFD57F cterm=bold
endfunction
autocmd vimrc ColorScheme * call s:ColorOverrides()

set termguicolors
" Pick background before loading the colorscheme, following macOS light/dark
" mode. Otherwise Vim starts with one variant and reloads the other once the
" terminal reports its background, which shows up as a flash.
" (ayu uses ayucolor for dark, and its light variant for light.)
if has('mac')
  let &background = system('defaults read -g AppleInterfaceStyle 2>/dev/null') =~? 'dark' ? 'dark' : 'light'
else
  set background=dark
endif
" The terminal's reported background color (OSC 11) then corrects the guess,
" e.g. when the terminal theme does not follow macOS. Since 'background' was
" set explicitly, Vim will not apply the reply itself; do it here, and only
" when it disagrees, so the usual case has no flash.
function! s:OnBgResponse()
  let m = matchlist(v:termrbgresp, 'rgb:\(\x\+\)/\(\x\+\)/\(\x\+\)')
  if empty(m)
    return
  endif
  let [r, g, b] = map(m[1:3], 'str2nr(v:val[0:1], 16)')
  let bg = (299 * r + 587 * g + 114 * b) / 1000 < 128 ? 'dark' : 'light'
  if &background !=# bg
    let &background = bg
  endif
endfunction
autocmd vimrc TermResponseAll background call s:OnBgResponse()
" Ask again when returning to Vim, to pick up a light/dark switch made while
" it was open.
autocmd vimrc FocusGained * if !empty(&t_RB) | call echoraw(&t_RB) | endif
let ayucolor="mirage"
colorscheme ayu

let g:airline_powerline_fonts = 1

if !exists('g:airline_symbols')
  let g:airline_symbols = {}
endif
let g:airline_symbols.dirty = '[*]'
let g:airline_symbols.colnr = ' :'
let g:airline_extensions = ['branch']
let g:airline#extensions#branch#displayed_head_limit = 10

map ga <Plug>(EasyAlign)

" Rust

let g:rustfmt_autosave = 1

" Markdown

let g:vim_markdown_fenced_languages = []

" ----------------------------------------------------------------------------
" OS Specific Settings
" ----------------------------------------------------------------------------

if filereadable(expand('~/.vimrc-os'))
  source ~/.vimrc-os
endif
