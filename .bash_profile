# shellcheck shell=bash disable=SC1091,SC2016,SC2154,SC2123
# https://github.com/koalaman/shellcheck/issues/1845
# /etc/skel/.bash_profile

if [[ -z $PBS_O_WORKDIR ]]; then
	if [[ -f ~/.local/share/gentoo/startprefix ]] && [[ -z $ZSH_VERSION ]]; then
		# You appear to be in prefix already
		# Leaving Gentoo Prefix with exit status 255
		SHELL=zsh exec ~/.local/share/gentoo/startprefix
	fi

	# Add ~/.local/state/nix/profile/bin to $PATH
	if [[ -f /nix/var/nix/profiles/default/etc/profile.d/nix.sh ]] && [[ -z $NIX_SSL_CERT_FILE ]]; then
		# shellcheck source=/dev/null
		. /nix/var/nix/profiles/default/etc/profile.d/nix.sh
	fi

	# for tty
	if [[ -f ~/.xprofile ]] && [[ -z $PYTHONSTARTUP ]]; then
		# shellcheck source=.xprofile
		. ~/.xprofile
	fi

	if [[ -f ~/.local/share/zinit/plugins/_pass/pass.sh ]]; then
		# shellcheck source=/dev/null
		. ~/.local/share/zinit/plugins/_pass/pass.sh
	fi

	if [[ -f ~/.local/share/zinit/plugins/_git/debmake.sh ]]; then
		# shellcheck source=/dev/null
		. ~/.local/share/zinit/plugins/_git/debmake.sh
	fi

	if [[ -f ~/.local/share/zinit/plugins/_perl/brew.sh ]]; then
		# shellcheck source=/dev/null
		. ~/.local/share/zinit/plugins/_perl/brew.sh
	fi

	# neomutt
	export EMAIL="$DEBEMAIL"

	has_cmd() {
		local opt
		for opt; do
			if command -v "$opt" >/dev/null; then
				continue
			else
				return $?
			fi
		done
	}

	# adb shell doesn't have $LANG
	if [[ -z $LANG ]]; then
		export LANG=en_US.UTF-8
	fi

	dirs=("${XDG_STATE_HOME:-"$HOME/.local/state"}/nix/profile/bin")
	for dir in "${dirs[@]}"; do
		if [[ -d $dir ]]; then
			PATH="$dir${PATH:+:}$PATH"
		fi
	done
	# interactively
	export FZF_HISTORY_DIR
	if [[ $OS == Windows_NT ]]; then
		export BROWSER=start
		export PYTHONUTF8=1
		PATH="$PATH${PATH:+:}$HOME/AppData/Local/Microsoft/WindowsApps"
		FZF_HISTORY_DIR="$(cygpath -w "${XDG_DATA_HOME:-$HOME/.local/share}"/fzf | sed 's=\\=\\\\=g')"
	else
		FZF_HISTORY_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fzf"
	fi
	if [[ $OSTYPE == cygwin ]]; then
		export CYGWIN=winsymlinks:nativestrict
		PATH="$PATH${PATH:+:}/proc/cygdrive/c/cygwin"
	elif [[ $OSTYPE == msys ]]; then
		export MSYS=winsymlinks:nativestrict
		PATH="$PATH${PATH:+:}/proc/cygdrive/c/msys64"
	elif [[ $OSTYPE == darwin* ]]; then
		export BROWSER=open
	elif [[ $OSTYPE == linux-android ]]; then
		ANDROID_API_LEVEL="$(clang --print-target-triple)"
		export ANDROID_API_LEVEL="${ANDROID_API_LEVEL##*android}"
		export GI_TYPELIB_PATH="$PREFIX/lib/girepository-1.0"
		export XDG_DATA_DIRS="$PREFIX/share"
		PATH="$PATH${PATH:+:}/system/bin:/system_ext/bin:/product/bin:/vendor/bin"
		if [[ -n $DISPLAY ]] && has_cmd gio; then
			export BROWSER='gio open'
		else
			export BROWSER=termux-open
		fi
	elif [[ "${SHELL#"$HOME"/.local/share/gentoo}" != "$SHELL" ]]; then
		PATH="/usr/local/bin:/usr/local/sbin${PATH:+:}$PATH"
	else
		dirs=(/nix/var/nix/profiles/default/bin)
		for dir in "${dirs[@]}"; do
			if [[ -d $dir ]]; then
				PATH="$dir${PATH:+:}$PATH"
			fi
		done
	fi
	unset dirs dir

	if has_cmd nix-shell; then
		export NIX_PATH=nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos:nixos-config=/etc/nixos/configuration.nix:/nix/var/nix/profiles/per-user/root/channels
	fi

	if has_cmd manpager; then
		if has_cmd less; then
			version="$(less --version)" version=${version#less } version=${version%% *}
			if ((version > 600)); then
				MANPAGER='manpager | less --pattern=^\\S+'
			else
				MANPAGER='manpager | less'
			fi
			unset version
		else
			MANPAGER=manpager
		fi
		export MANPAGER
	fi

	# less
	export LESS='-r -M -S -I --mouse'

	# https://github.com/junegunn/fzf/blob/master/ADVANCED.md#ripgrep-integration
	# rg foo | fzf
	# --preview-window=...,~4 will avoid ps's preview provided by fzf-tab
	# -d$"\0"
	[ -d "$FZF_HISTORY_DIR" ] || mkdir -p "$FZF_HISTORY_DIR"
	export FZF_DEFAULT_OPTS="--history=$FZF_HISTORY_DIR/fzf.txt
	-m
	-d:
	--ansi
	--reverse
	--prompt='❯ '
	--pointer=❯
	--marker=✓
	--bind=tab:down
	--bind=btab:up
	--bind=ctrl-j:jump
	--bind=ctrl-k:kill-line
	--bind=ctrl-n:down
	--bind=ctrl-p:up
	--bind=alt-j:previous-history
	--bind=alt-k:next-history
	--bind=ctrl-q:clear-query
	--bind=alt-a:first
	--bind=alt-e:last
	--bind=alt-N:toggle-out
	--bind=alt-P:toggle-in
	--bind=ctrl-space:toggle
	--bind=ctrl-o:toggle-all
	--bind=ctrl-g:deselect-all
	--bind=alt-g:select-all
	--bind=ctrl-s:toggle-search
	--bind='ctrl-\\:toggle-sort'
	--bind=ctrl-^:toggle-preview-wrap
	--bind=ctrl-x:toggle-preview
	--bind=alt-p:preview-up
	--bind=alt-n:preview-down
	--bind=ctrl-v:preview-page-down
	--bind=alt-v:preview-page-up
	--bind=ctrl-r:preview-half-page-down
	--bind=alt-r:preview-half-page-up
	--bind='alt-<:preview-top'
	--bind='alt->:preview-bottom'
	--bind='ctrl-]:change-preview-window(bottom|right)'
	--bind='alt-space:change-preview-window(+{2}+3/3,~3|+{2}+3/3,~1|)'"
	if [[ $OS != Windows_NT ]]; then
		FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS
	--preview='bat --color=always --highlight-line={2} {1} 2> /dev/null || less {1}'"
	fi

	# brew
	export HOMEBREW_BAT=true
	export HOMEBREW_BOOTSNAP=true
	export HOMEBREW_BOTTLE_DOMAIN=https://mirrors.bfsu.edu.cn/homebrew-bottles
	export HOMEBREW_API_DOMAIN="$HOMEBREW_BOTTLE_DOMAIN/api"
	export HOMEBREW_GIT_NAME="$DEBFULLNAME"
	export HOMEBREW_GIT_EMAIL="$EMAIL"
	export HOMEBREW_GITHUB_API_TOKEN="$HOMEBREW_GITHUB_PACKAGES_TOKEN"

	# repo
	export REPO_URL=https://mirrors.bfsu.edu.cn/git/git-repo

	# direnv
	export DIRENV_LOG_FORMAT=

	# minicom
	export MINICOM=-w

	# node
	export NODE_ENV=development
	if [[ -f /usr/share/fzf-tab-completion/node/fzf-node-completion.js ]]; then
		export NODE_OPTIONS='-r /usr/share/fzf-tab-completion/node/fzf-node-completion.js'
	fi
	if has_cmd node-prototype-repl; then
		NODE_REPL_EXTERNAL_MODULE="$(command -v node-prototype-repl)"
		export NODE_REPL_EXTERNAL_MODULE
	fi
	if [[ -z $TMUX_PANE && $TERM == tmux-256color ]]; then
		export TERM=xterm-256color
	fi

	# ssh
	if [[ -n $SSH_TTY ]]; then
		export GPG_TTY=$SSH_TTY
	fi
fi
