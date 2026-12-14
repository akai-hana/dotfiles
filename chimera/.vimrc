source $VIMRUNTIME/defaults.vim

" respect .editorconfig files
packadd! editorconfig

syntax on
set nomodeline
set background=dark
set nocompatible
set shiftwidth=4

set bs=2       " Allow backspacing over everything in insert mode
set ai         " Always set auto-indenting on
set history=50 " keep 50 lines of command history
set ruler      " Show the cursor position all the time

" Don't use Ex mode, use Q for formatting
map Q gq

" When doing tab completion, give the following files lower priority.
set suffixes+=.info,.aux,.log,.dvi,.bbl,.out,.o,.lo

" Uncomment the following to have Vim jump to the last position when
" reopening a file
au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

" Uncomment the following to have Vim load indentation rules and plugins
" according to the detected filetype.
filetype plugin indent on

" The following are commented out as they cause vim to behave a lot
" differently from regular Vi. They are highly recommended though.
set showcmd    " Show (partial) command in status line.
set showmatch  " Show matching brackets.
set ignorecase " Do case insensitive matching
set smartcase  " Do smart case matching
set incsearch  " Incremental search
set autowrite  " Automatically save before commands like :next and :make
set hidden     " Hide buffers when they are abandoned
set mouse=a    " Enable mouse usage (all modes)

" open vertical splits on the right
set splitright

" make colors coherent
" (this setting only makes sense with my xresources color palette)
set t_Co=16

" basic number and relative number on the left
set rnu
set nu

"" improve visual mode block indenting
" remains in visual mode after block indenting, to not have to re-enter it every time
vnoremap < <gv
vnoremap > >gv

"" `-clipboard`-compiled vim system clipboard bypass
" lets you copy a register to system clipboard with <"+y> even if your vim
" doesn't have clipboard support (which is the case of lots of default
" distro-provided vim builds)
vnoremap <silent> "+y  y:call  system('xclip -selection clipboard', @")<CR>
nnoremap <silent> "+yy yy:call system('xclip -selection clipboard', @")<CR>
nnoremap <silent> "+y y:call   system('xclip -selection clipboard', @")<CR>

" Plugin list starts here
call plug#begin('~/.vim/plugged')

Plug 'tpope/vim-sensible'   " 'Think of sensible.vim as one step above nocompatible' -tpope

Plug 'jiangmiao/auto-pairs' " also a sensible default
Plug 'akai-hana/vim-surround'  " cs'` to change 'text' to `text`

Plug 'ziglang/zig.vim'      " ... Except Zig which doesn't work for some reason

Plug 'mhinz/vim-startify' " better menu screen with numerical file selection history

Plug 'vim-airline/vim-airline'        " Better terminal bottom bar
Plug 'vim-airline/vim-airline-themes' " base16 support (native terminal colors)

Plug 'tpope/vim-commentary'    " `gcc` || `gc<motion>`
Plug 'junegunn/vim-easy-align' " `vipga<symbol>` || `gaip<symbol>`

" Plug 'wfxr/minimap.vim' " Cool minimap
Plug 'preservim/nerdtree'

Plug 'vimsence/vimsence'

Plug 'gko/vim-coloresque' " ?

" live GitHub-style markdown preview in a browser window, synced with your cursor
" (downloads a prebuilt server on install; no Node.js needed; loaded eagerly so its
" buffer-local commands always exist in markdown buffers)
Plug 'iamcco/markdown-preview.nvim', { 'do': { -> mkdp#util#install() } }

Plug 'leafgarland/typescript-vim'
Plug 'peitalin/vim-jsx-typescript' " Needed if you work with .tsx / React files

call plug#end()

let mapleader = "\<Space>"
nnoremap <Leader>h ^dwipick <Esc>j
nnoremap <Leader>j ^dwisquash <Esc>j
nnoremap <Leader>k ^dwifixup <Esc>j
nnoremap <Leader>l ^dwireword <Esc>j

syntax on
filetype plugin on

" trigger a highlight in the appropriate direction when pressing these keys:
let g:qs_highlight_on_keys = ['f', 'F', 't', 'T']

" vim-easy-align binds setup
" start interactive EasyAlign in visual mode (e.g. vipga)
xmap ga <Plug>(EasyAlign)

" start interactive EasyAlign for a motion/text object (e.g. gaip)
nmap ga <Plug>(EasyAlign)

" minimap and airline xresources theme init
let g:minimap_auto_start = 1      " enable minimap
let g:airline_theme = 'base16'    " Xresources
let g:zig_fmt_autosave = 0        " no auto formatting on file save

" ---------------------------------------------------------------------------
" Markdown: live preview (markdown-preview.nvim)
" ---------------------------------------------------------------------------

" make sure *.md is always detected as markdown (older Vims guess modula2)
augroup mdfiletype
  autocmd!
  autocmd BufNewFile,BufRead *.md set filetype=markdown
augroup END

" <Space>mp toggles the preview (markdown buffers only)
augroup mdpreviewmap
  autocmd!
  autocmd FileType markdown nnoremap <buffer> <Leader>mp :MarkdownPreviewToggle<CR>
augroup END

let g:mkdp_auto_start = 0     " 1 = open the preview whenever you open a .md file
let g:mkdp_auto_close = 1     " close the preview when you leave the markdown buffer
let g:mkdp_refresh_slow = 0   " 0 = update as you type, 1 = only on save / leaving insert
" let g:mkdp_theme = 'light'  " force 'light' or 'dark'; default follows your browser

" Open the preview in a new Firefox window. dwm tiles it next to your terminal.
" Note: Firefox blocks scripts from closing windows they didn't open, so
" g:mkdp_auto_close may leave the window open (close it with Mod+Shift+C, or set
" dom.allow_scripts_to_close_windows = true in about:config).
function! OpenMarkdownPreview(url) abort
  for l:b in ['firefox', 'firefox-esr']
    if executable(l:b)
      call system(l:b . ' --new-window ' . shellescape(a:url) . ' >/dev/null 2>&1 &')
      return
    endif
  endfor
  call system('xdg-open ' . shellescape(a:url) . ' >/dev/null 2>&1 &')
endfunction
let g:mkdp_browserfunc = 'OpenMarkdownPreview'

" quick'n'dirty patch to avoid screen desyncs on live servers messing with vim atomicity
autocmd BufWritePost * redraw!

" ---------------------------------------------------------------------------
" Markdown: inline emphasis (bold / italic / strikethrough)
" ---------------------------------------------------------------------------
" A terminal Vim cannot pick a font: it only sends attributes, and Ghostty
" renders them with the configured family (FiraCode Nerd Font Ret, see
" ~/.config/ghostty/config). Make sure the italic escape is available even if
" terminfo/tmux hides it, then define the markdown groups explicitly so
" **bold**, *italic* / _italic_, ***both***, ~~strike~~ and `code` keep their
" styling whatever the colorscheme does.

if !has('gui_running')
  if empty(&t_ZH) | let &t_ZH = "\e[3m"  | endif
  if empty(&t_ZR) | let &t_ZR = "\e[23m" | endif
endif

function! s:MarkdownEmphasis() abort
  hi markdownBold        term=bold        cterm=bold        gui=bold
  hi markdownItalic      term=italic      cterm=italic      gui=italic
  hi markdownBoldItalic  term=bold,italic cterm=bold,italic gui=bold,italic

  " keep the ** / * / _ / ~~ markers themselves plain
  hi markdownBoldDelimiter       term=NONE cterm=NONE gui=NONE
  hi markdownItalicDelimiter     term=NONE cterm=NONE gui=NONE
  hi markdownBoldItalicDelimiter term=NONE cterm=NONE gui=NONE
  hi markdownStrikeDelimiter     term=NONE cterm=NONE gui=NONE

  " GitHub-flavoured ~~strikethrough~~
  hi markdownStrike term=strikethrough cterm=strikethrough gui=strikethrough

  " inline `code` and fenced blocks: teal (cterm 14) from the xresources palette
  hi markdownCode      term=NONE cterm=NONE ctermfg=14 gui=NONE
  hi markdownCodeBlock term=NONE cterm=NONE ctermfg=14 gui=NONE
endfunction

augroup markdown_emphasis
  autocmd!
  autocmd ColorScheme,Syntax * call s:MarkdownEmphasis()
augroup END
call s:MarkdownEmphasis()
