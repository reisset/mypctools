# LiteFish: fish with modern CLI tools. Part of mypctools.
# Sourced from ~/.config/fish/config.fish. This file lives in the mypctools
# clone and changes with every `mypctools update`: put personal additions in
# config.fish instead.

# Login shells and scripts need these too
fish_add_path -g ~/.local/bin
set -gx EDITOR micro

if status is-interactive
    set -g fish_greeting
    set -gx FZF_DEFAULT_OPTS --multi

    command -q starship; and starship init fish | source
    command -q zoxide; and zoxide init fish | source
    if command -q fzf
        fzf --fish | source
        # fish's own Ctrl+R stays; fzf keeps Ctrl+T (files) and Alt+C (cd)
        bind \cr history-pager
    end

    # Same replacements as LiteBash (scripts/shared/shell/aliases.sh)
    if command -q eza
        alias ls 'eza -lh --group-directories-first --icons=auto'
        alias ll 'eza -alh --group-directories-first --icons=auto'
        alias lt 'eza --tree --level=2 --long --icons --git'
    else
        alias ll 'ls -alh'
    end
    command -q bat; and alias cat 'bat --paging=never'
    command -q btop; and alias top btop
    if command -q micro
        alias vim micro
        alias nano micro
    end

    # Abbreviations expand as you type, so the full command is what runs and
    # what lands in history
    abbr -a g git
    abbr -a gs git status
    abbr -a ga git add
    abbr -a gc git commit
    abbr -a gp git push
    abbr -a gl git pull
    abbr -a lg lazygit
    abbr -a c clear
    abbr -a h history
    abbr -a q exit
    abbr -a md mkdir -p
    abbr -a rd rmdir
    abbr -a please sudo
    # `..` needs nothing: fish changes directory when you type a path
    abbr -a ... cd ../..
    abbr -a .... cd ../../..
    # The claude bundle adds cdsp to ~/.bashrc only
    command -q claude; and abbr -a cdsp claude --dangerously-skip-permissions

    # List the directory after every cd, z or typed path
    function __litefish_auto_ls --on-variable PWD
        status is-command-substitution; and return
        if command -q eza
            eza -lh --group-directories-first --icons=auto
        else
            command ls -lh --color=auto
        end
    end

    function mkcd --description 'Create a directory and cd into it'
        mkdir -p $argv[1]; and cd $argv[1]
    end

    function extract --description 'Extract any archive'
        if not test -f "$argv[1]"
            echo "'$argv[1]' is not a valid file"
            return 1
        end
        switch $argv[1]
            case '*.tar.bz2' '*.tbz2'
                tar xjf $argv[1]
            case '*.tar.gz' '*.tgz'
                tar xzf $argv[1]
            case '*.tar.xz'
                tar xJf $argv[1]
            case '*.tar'
                tar xf $argv[1]
            case '*.bz2'
                bunzip2 $argv[1]
            case '*.gz'
                gunzip $argv[1]
            case '*.zip'
                unzip $argv[1]
            case '*.Z'
                uncompress $argv[1]
            case '*.7z'
                7z x $argv[1]
            case '*.rar'
                unrar x $argv[1]
            case '*'
                echo "'$argv[1]' cannot be extracted"
                return 1
        end
    end

    function tools --description 'Quick reference for the CLI tools'
        set -l ref ~/.local/share/litefish/TOOLS.md
        bat --paging=never $ref 2>/dev/null; or command cat $ref
    end

    # Ghostty and Kitty load their shell integration into the shell they
    # start. After the hand-off (handoff.sh) that shell was bash, so load it
    # into fish here: it gives Ghostty's ssh helper, prompt marks and cursor.
    if set -q LITEFISH_ACTIVE
        set -l ghostty_fish "$GHOSTTY_RESOURCES_DIR/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish"
        if set -q GHOSTTY_RESOURCES_DIR; and test -f $ghostty_fish
            source $ghostty_fish
        end
        set -l kitty_fish "$KITTY_INSTALLATION_DIR/shell-integration/fish/vendor_conf.d/kitty-shell-integration.fish"
        if set -q KITTY_INSTALLATION_DIR; and test -f $kitty_fish
            set -g KITTY_SHELL_INTEGRATION enabled
            source $kitty_fish
            set -p fish_complete_path "$KITTY_INSTALLATION_DIR/shell-integration/fish/vendor_completions.d"
        end
    end
end
