#!/bin/bash source-this-script
shopt -qs extglob

: ${GIT_WCDOEXTENSIONS_WRAPPEE:?}   # The command that uses the extensions.
# GIT_WCDOEXTENSIONS_CORE   # The core command that is being wrapped and will finally execute. Defaults to $GIT_WCDOEXTENSIONS_WRAPPEE.
: ${GIT_WCDOEXTENSIONS_DASHDASH_ARGS_BEFORE_SIMPLECOMMAND?}   # Flag whether there are -- ARGS [...] before a [-- SIMPLECOMMAND] (like in wcdo).
: ${GIT_WCDOEXTENSIONS_WHAT:=CONFIGURED SUBJECTS}

: ${SHELL:=bash}
printf -v quotedShell '%q' "$SHELL"

# A --color argument is not supported.
# Enable the user to abort the iteration via a special exit status.
typeset -ra shellCommandWcdoArgs=(--no-git-color --abort-on 126)
# Because of the interactive shell, we must not interfere with terminal access,
# so no header (the shell prompt will indicate the working directory, anyway),
# and no paging.
typeset -ra shellInteractiveWcdoArgs=(--no-git-color --interactive --abort-on 126)

printExtendedUsage()
{
    local wrapper="$GIT_WCDOEXTENSIONS_WRAPPER"; [ -n "$wrapper" ] || wrapper="$(basename "$1")"
    local splitPattern='/^Note:/'
    "$GIT_WCDOEXTENSIONS_WRAPPEE" --help 2>&1 | sed \
	-e "${splitPattern},\$d" \
	-e '/^Usage:$/N' -e '/\(^\|\n\)Usage: */{ s/\(^\|\n\)\(Usage: *\)\?\([^ ]\+ \)*'"${GIT_WCDOEXTENSIONS_WRAPPEE} /\\1\\2${wrapper}"' [--untracked|--dirty|--stageable|--wips [(+|-)CHECK [(+|-)...]|--uprogress [(+|-)CHECK [(+|-)...]]|--same-branch [-b|--branch BRANCH]] /; }'
    local what="$GIT_WCDOEXTENSIONS_WHAT"
    cat <<HELPTEXT

Supports the following special commands and options:
    repo-missing	    Show $what that are
			    not yet under Git source control.
    [branch-range] counts* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Count and add up the amount of commits in
			    $what that fall into
			    the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] countmaxdaycommitsall* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Determine the maximum number of commits in a day in
			    $what that fall into
			    the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] commitsperdayall* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Determine the average number of commits in a day in
			    $what that fall into
			    the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] commitages [COMMITAGE-ARGS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Calculate / test the age (time of commit) of the
			    commits in $what
			    that fall into the logged range of all branches and
			    tags.
			    [branch-range] is td, year, etc.
    [branch-range] (who(when|first|last)all|*(when|first|last)all)(|st|i|I|samefiles) [WHOWHEN-ARGS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Show the earliest and/or latest commit dates by name
			    of the commits in $what
			    that fall into the logged range of all branches and
			    tags.
			    [branch-range] is td, year, etc.
    [branch-range] countsleaderboard* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    List $what
			    ordered by the amount of commits in the logged range
			    of all branches and tags (omitting those without any
			    commits). [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] commitkeywordtallies* [OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Report counts and percentages of commit message
			    keywords or scopes in $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] committaskidtallies* [OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Report counts and percentages of external task IDs
			    at the beginning of the commit summary in
			    $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] churnall* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Show sorted number of changes per file in
			    $what that
			    fall into the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] activityall* [ACTIVITY-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Show sorted number of changes per file in
			    $what that
			    fall into the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] logs-distribution* [LOGDISTRIBUTION-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Print the distribution of the number of commits in
			    $what that
			    fall into the logged range of all branches and tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] turmoilall* [TURMOIL-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Sorted Git log starting with the entries having the
			    most changes in $what
			    that fall into the logged range of all branches and
			    tags.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] br-lifetimes* [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches in all branches and tags of
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] br-lifetimesbyeach [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches for each user in all branches and tags of
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
    [branch-range] br-lifetimes*over{time,weeks,months,years} [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches staggered for date ranges in all branches
			    and tags of
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] logs-msgstat* [LOGMSGSTAT-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    One-line statistics about the size of commit
			    messages (excluding trailers and quoted parts) in
			    $what [that happened in
			    the logged range] of all branches and tags.
			    [branch-range] is td, year, etc. * stands for any
			    filter (mine, team, ...)
    [branch-range] logs-msgstatbyeach [LOGMSGSTAT-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line statistics about the size of commit
			    messages (excluding trailers and quoted parts) for
			    each user in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
    [branch-range] logs-msgstat*over{time,weeks,months,years} [LOGMSGSTAT-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line statistics about the size of commit
			    messages (excluding trailers and quoted parts)
			    staggered for date ranges in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] logs-sizestat* [LOGSIZESTAT-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    One-line statistics about the size of commits in
			    $what [that happened in
			    the logged range] of all branches and tags.
			    [branch-range] is td, year, etc. * stands for any
			    filter (mine, team, ...)
    [branch-range] logs-sizestatbyeach [LOGSIZESTAT-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line statistics about the size of commits for
			    each user in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
    [branch-range] logs-sizestat*over{time,weeks,months,years} [LOGSIZESTAT-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line statistics about the size of commits
			    staggered for date ranges in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    prs-reviewduration* [PRREVIEWDURATION-OPTIONS ...]
			    Print durations from the opening / request of a pull
			    request review to the actual review / comments on
			    the PR in ${what}.
			    * stands for any filter (mine, team, ...)
    prs-reviewdurationbyeach [PRREVIEWDURATION-OPTIONS ...]
			    Print durations from the opening / request of a pull
			    request review to the actual review / comments on
			    the PR for each reviewer separately in
			    ${what}.
    prs-reviewduration*over{time,weeks,months,years} [PRREVIEWDURATION-OPTIONS ...]
			    Print durations from the opening / request of a pull
			    request review to the actual review / comments on
			    the PR staggered for date ranges in
			    ${what}.
			    * stands for any filter (mine, team, ...)
    untracked-sh [COMMAND ...]
			    Open an interactive shell / execute COMMAND in
			    $what that have
			    new files not yet added to version control (and not
			    covered by the ignore patterns).
			    You can abort the iteration by exiting the shell
			    with exit status 126.
    --untracked		    Also available as a standalone predicate (to combine
			    with other COMMAND(s)).
    dirty-sh [COMMAND ...]  Open an interactive shell / execute COMMAND in
			    $what that have
			    uncommitted changes. You can abort the iteration by
			    exiting the shell with exit status 126.
    --dirty		    Also available as a standalone predicate (to combine
			    with other COMMAND(s)).
    stageable-sh [COMMAND ...]
			    Open an interactive shell / execute COMMAND in
			    $what that have
			    new files not yet added to version control (and not
			    covered by the ignore patterns) and/or files with an
			    unstaged modification.
			    Equivalent to untracked + dirty - staged files.
			    You can abort the iteration by exiting the shell
			    with exit status 126.
    --stageable		    Also available as a standalone predicate (to combine
			    with other COMMAND(s)).
    wips [WIPS-ARGS ...]
			    Test whether $what
			    have work in progress.
    wips-sh [(+|-)CHECK [(+|-)...]] [COMMAND ...]
			    Open an interactive shell / execute COMMAND in
			    $what that have
			    work in progress. You can abort the iteration by
			    exiting the shell with exit status 126.
    --wips [(+|-)CHECK [(+|-)...]]
			    Also available as a standalone predicate (to combine
			    with other COMMAND(s)).
    fetchdate [--absolute|-a|--epoch] $(datediff --get-short-usage 2>/dev/null) [[-r|--remote] REMOTE [...]]
			    Show when (any) remote was last fetched if it
			    matches the condition. Allows to identify repos in
			    need of an update.
    ufetch [--gui|--terminal|--none]
			    Fetch all upstream changes, and show a log of
			    changes.
    uprogress [WIPS-ARGS ...]
			    Test whether changes in upstream have been fetched
			    that could be incorporated into
			    $what.
			    Ignores local customizations and private files that
			    may happen when just following an upstream repo.
    uprogress-sh [(+|-)CHECK [(+|-)...]] [COMMAND ...]
			    Open an interactive shell / execute COMMAND in
			    $what that have
			    changes in upstream that could be incorporated.
			    You can abort the iteration by exiting the shell
			    with exit status 126.
    --uprogress [(+|-)CHECK [(+|-)...]]
			    Also available as a standalone predicate (to combine
			    with other COMMAND(s)).
    --same-branch	    Only consider $what
			    that are on the same branch as the current working
			    copy / also have the passed -b|-branch BRANCH.
    --branch|-b BRANCH	    Use a different branch than the current working
			    copy's for --same-branch, and consider
			    $what that have
			    (not necessarily are on) that BRANCH.
    --with-remote	    Only consider $what
			    that have a remote configured.
    --without-remote	    Only consider purely local
			    $what
			    that do not have a remote configured.
HELPTEXT
    [ "$GIT_WCDOEXTENSIONS_ADDITIONAL_EXTENSIONS" ] && printf '%s\n' "$GIT_WCDOEXTENSIONS_ADDITIONAL_EXTENSIONS"
    "$GIT_WCDOEXTENSIONS_WRAPPEE" --help 2>&1 | sed -e "${splitPattern}p" -e "1,${splitPattern}d"
}

logonlyStdinExtension()
{
    local stdinCommand="${1:?}"; shift
    local logonlyGitCommand="${1:?}"; shift
    # Supply any arguments both to the command that gets iterated over, and to the
    # command that accumulates and reports the data (it will ignore the log
    # options).
    wcdoArgs+=(--no-header --skip-files --no-git-color --separate-errors)
    args=($logonlyGitCommand --log-only "$@")
    accumulationCommand=($stdinCommand --stdin "$@")
}

repodoLogonlyStdinExtension()
{
    # Variant of logonlyStdinExtension() that iterates over all branches and tags in
    # the repo. As we're iterating over working copies, we're interested in the
    # bigger picture, so just considering the current branch is not enough.
    local refdoAdditionalArgs="${1?}"; shift
    local stdinCommand="${1:?}"; shift
    local logonlyGitCommand="${1:?}"; shift
    wcdoArgs+=(--no-header --skip-files --no-git-color --separate-errors)
    # Note: Using --wrapper-exec so the user can still supply git-reporefdo
    # arguments (like --local).
    args=(reporefdo --no-header --no-git-color $refdoAdditionalArgs --wrapper-exec $logonlyGitCommand --log-only "${GIT_REFDO_REVISION_MARKER:-{\}}" "${GIT_REFDO_EXEC_END-;}" "$@")
    accumulationCommand=($stdinCommand --stdin "$@")
}

countsleaderboardExtension()
{
    local refdoAdditionalArgs="${1?}"; shift
    local countCommand="${1:?}"; shift
    export HEADER_ALWAYS_NEWLINE=t HEADER_COLON=$'\t' HEADER_NEWLINE='' HEADER_SEPARATOR='' # Tab-separated single line header format for postprocessing.
    wcdoArgs+=(--skip-files --no-git-color --separate-errors)
    args+=(reporefdo --wrapping --no-header --no-git-color $refdoAdditionalArgs $countCommand --skip-empty "${GIT_REFDO_REVISION_MARKER:-{\}}" "$@")
    accumulationCommand=(accumulateLeaderboard)
}

accumulateLeaderboard()
{
    typeset -a pager=("${PAGER:-less}" --RAW-CONTROL-CHARS); [ -t 1 ] || pager=()
    sort --field-separator $'\t' --key 2,2 --numeric-sort --reverse \
	| truncateLongTail --field-separator $'\t' -1 \
	| eval "column -s \$'\t' -t" \
	"${pager:+|}" '"${pager[@]}"'
}

byEachCommandExtension()
{
    local aggregateCommandConfigVarPrefix="${1:?}"; shift
    local byEachCommand="${1:?}"; shift
    local scopedAndFilteredByEachCommand="${1:?}"; shift
    local wcdoCommand="$(basename -- "$0")"; wcdoCommand="${wcdoCommand#git-}"
    local quotedWcdoCommand; printf -v quotedWcdoCommand '%q ' "$wcdoCommand" "${wcdoCommandArgs[@]}" --no-header --no-git-color --separate-errors "${wcdoArgs[@]}" "${dashdashArgs[@]}" "${args[@]}"

    # The current wcdo-command needs to be injected into git-segregated-user-command
    # to obtain all users found in all working copies (not just the current
    # (potentially unrelated) one), and into $byEachCommand to iterate over all
    # working copies (for each user).
    eval "export ${aggregateCommandConfigVarPrefix}_AGGREGATE_COMMAND=\"\${quotedWcdoCommand}\${scopedAndFilteredByEachCommand}\""
    GIT_SEGREGATEDUSERCOMMAND_AGGREGATE_COMMAND="${quotedWcdoCommand}" \
	exec $byEachCommand "$@"
    # The exec aborts the original execution here, but that's fine as we'll be
    # invoked repeatedly for each user.
}

overtimeCommandExtension()
{
    local aggregateCommandConfigVarPrefix="${1:?}"; shift
    local overtimeCommand="${1:?}"; shift
    local scopedAndFilteredOvertimeCommand="${1:?}"; shift
    local wcdoCommand="$(basename -- "$0")"; wcdoCommand="${wcdoCommand#git-}"
    local quotedWcdoCommand; printf -v quotedWcdoCommand '%q ' "$wcdoCommand" "${wcdoCommandArgs[@]}" --no-header --no-git-color --separate-errors "${wcdoArgs[@]}" "${dashdashArgs[@]}" "${args[@]}"

    # The current wcdo-command needs to be injected into $overtimeCommand to iterate
    # over all working copies (for each date range).
    # Similar to byEachCommandExtension(), we need to obtain the oldest commit age
    # across all working copies here for the maximum date range.
    eval "export ${aggregateCommandConfigVarPrefix}_AGGREGATE_COMMAND=\"\${quotedWcdoCommand}\${scopedAndFilteredOvertimeCommand}\""
    GIT_PASTTIMESCOMMAND_AGGREGATE_COMMAND="${quotedWcdoCommand}" \
	exec $overtimeCommand "$@"
    # The exec aborts the original execution here, but that's fine as we'll be
    # invoked repeatedly for each user.
}

typeset -a wcdoArgs=()
typeset -a wcdoCommandArgs=()
let dashdashCnt=0
typeset -a dashdashArgs=()  # Including any -- (as executeCommand() needs to pass authentic arguments along).
typeset -a customArgs=()
typeset -a unknownOptions=()   # Non-wcdo options after -- ARGS ... --; these must be handled by the client; executeCommand() ignores them.
typeset -a args=()
typeset -a accumulationCommand=()
isSameBranch=
branch=

parseCommand()
{
    while [ $# -ne 0 ]
    do
	${DEBUG:+debuglogf 'Parsing %s' "$1"}
	case "$1" in
	    --help|-h|-\?)  shift; printExtendedUsage "$0"; exit 0;;

	    --untracked)    shift; wcdoArgs+=(--predicate-command 'git untracked');;
	    --dirty)	    shift; wcdoArgs+=(--predicate-command 'git-dirty --quiet');;
	    --stageable)    shift; wcdoArgs+=(--predicate-command 'git-stageable');;
	    --wips|--uprogress)
			    case "$1" in
				--wips)		predicateCommand='git wips';;
				--uprogress)	predicateCommand='git-existsremote upstream && git-progresswips';;
				*)		printf >&2 'ASSERT: Unhandled flag: %s\n' "$1"; exit 3;;
			    esac; shift
			    typeset -a wipsArgs=()
			    while [ $# -gt 0 ] && [[ "$1" =~ ^[+-][[:alpha:]]+$ ]]
			    do
				wipsArgs+=("$1"); shift
			    done
			    quotedWipsArgs=; [ ${#wipsArgs[@]} -gt 0 ] && printf -v quotedWipsArgs '%q ' "${wipsArgs[@]}"
			    wipsQuietArg='--quiet'; if [ $# -eq 0 ]; then
				# DWIM: When no COMMAND is given, don't print
				# the default working copy root / submodule
				# name, but instead keep the git-wips output.
				wipsQuietArg=''
				wcdoArgs+=(--no-git-color)
				args=(exec true)
			    fi
			    wcdoArgs+=(--predicate-command "$predicateCommand ${wipsQuietArg}${wipsQuietArg:+ }${quotedWipsArgs}")
			    ;;
	    --same-branch)  shift; isSameBranch=t;;
	    --branch|-b)    shift; branch="${1:?}"; shift;;
	    --with-remote)  shift; wcdoArgs+=(--predicate-command 'git-existsremote');;
	    --without-remote)
			    shift; wcdoArgs+=(--predicate-command '! git-existsremote');;

	    --)		    let dashdashCnt+=1
			    if [ "$GIT_WCDOEXTENSIONS_DASHDASH_ARGS_BEFORE_SIMPLECOMMAND" ]; then
				case $dashdashCnt in
				    1)	if [ ${#dashdashArgs[@]} -eq 0 ]; then
					    # -- ARGS
					    dashdashArgs+=("$1"); shift
					else
					    # ARGS ... --
					    dashdashArgs+=("$1"); shift
					    case "$1" in
						--) shift; break;;  # XXX: ARGS ... -- --
						-*) ;;
						*)  break;;
					    esac
					    dashdashCnt=2
					fi
					;;
				    2)	# -- ARGS ... --
					dashdashArgs+=("$1"); shift
					case "$1" in
					    --) shift; break;;  # XXX: ARGS ... -- --
					    -*) ;;
					    *)  break;;
					esac
					;;
				    *)	wcdoArgs+=("$1"); shift; break;;
				esac
			    else
				wcdoArgs+=("$1"); shift
				break
			    fi
			    ;;
	    -*)		    if [ "$GIT_WCDOEXTENSIONS_DASHDASH_ARGS_BEFORE_SIMPLECOMMAND" ] \
				&& [ \( $dashdashCnt -eq 0 -a ${#dashdashArgs[@]} -gt 0 \) -o $dashdashCnt -eq 1 ]
			    then
				# Inside [--] ARGS ...
				dashdashArgs+=("$1"); shift
			    elif type -t -- wcdoParseCustom >/dev/null \
				&& argCount=$(wcdoParseCustom --understands "$@")
			    then
				customArgs+=("${@:1:argCount}")
				shift $argCount
			    elif [ $? -eq 2 ]; then
				exit 2
			    elif argCount=$("${GIT_WCDOEXTENSIONS_CORE:-$GIT_WCDOEXTENSIONS_WRAPPEE}" --understands "$@"); then
				wcdoArgs+=("${@:1:argCount}")
				shift $argCount
			    elif [ $? -eq 2 ]; then
				exit 2
			    else
				{ echo "ERROR: Unknown option \"$1\"!"; echo; printExtendedUsage "$0"; } >&2; exit 2
			    fi
			    ;;
	    *)		    if [ "$GIT_WCDOEXTENSIONS_DASHDASH_ARGS_BEFORE_SIMPLECOMMAND" ]; then
				if [ $dashdashCnt -ge 2 ]; then
				    # Already saw -- ARGS ... --
				    case "$1" in
					-*) unknownOptions+=("$1"); shift;;
					*)  break;;
				    esac
				else
				    dashdashArgs+=("$1"); shift
				fi
			    else
				break
			    fi
			    ;;
	esac
    done
    if [ "$isSameBranch" ]; then
	if [ -n "$branch" ]; then
	    printf -v quotedBranch '%q' "$branch"
	    wcdoArgs+=(--predicate-command "git-existsbr -- $quotedBranch")
	else
	    currentBranch="$(git-brname --real-branch-only)" || exit $?
	    printf -v quotedCurrentBranch '%q' "$currentBranch"
	    wcdoArgs+=(--predicate-command "[ \"\$(git-brname --real-branch-only 2>/dev/null)\" = $quotedCurrentBranch ]")
	fi
    fi

    ${DEBUG:+dump-args --on-debug -- "$@"}
    if [ ${#wcdoCommandArgs[@]} -eq 0 -a $# -eq 0 ]; then
	:
    elif [ "${1:0:1}" != '-' ]; then
	commandSubExtension="${wrapper:- does not exist}-$1-$2"
	commandExtension="${wrapper:- does not exist}-$1"
	if type -t "$commandSubExtension" >/dev/null; then
	    shift; shift	# The first two arguments are part of the extension.
	    $commandSubExtension "$@"
	    exit $?
	elif type -t "$commandExtension" >/dev/null; then
	    shift	# The first argument is part of the extension.
	    $commandExtension "$@"
	    exit $?
	fi

	case "$1" in
	    repo-missing)
		# Synthesized new command.
		shift
		wcdoArgs+=(--no-header --skip-files --foreign-command 'pwd' --command :)
		args=("$@")
		;;
	    untracked-sh)
		# Synthesized new command.
		shift
		wcdoArgs+=(--predicate-command 'git untracked')
		if [ $# -eq 0 ]; then
		    wcdoArgs+=("${shellInteractiveWcdoArgs[@]}" --command "$quotedShell -i")
		    echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		else
		    printf -v quotedSimpleCommand '%q ' "$@"
		    wcdoArgs+=("${shellCommandWcdoArgs[@]}" --command "${quotedSimpleCommand# }")
		fi
		;;
	    dirty-sh)
		# Synthesized new command.
		shift
		wcdoArgs+=(--predicate-command 'git-dirty --quiet')
		if [ $# -eq 0 ]; then
		    wcdoArgs+=("${shellInteractiveWcdoArgs[@]}" --command "$quotedShell -i")
		    echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		else
		    printf -v quotedSimpleCommand '%q ' "$@"
		    wcdoArgs+=("${shellCommandWcdoArgs[@]}" --command "${quotedSimpleCommand# }")
		fi
		;;
	    stageable-sh)
		# Synthesized new command.
		shift
		wcdoArgs+=(--predicate-command 'git-stageable')
		if [ $# -eq 0 ]; then
		    wcdoArgs+=("${shellInteractiveWcdoArgs[@]}" --command "$quotedShell -i")
		    echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		else
		    printf -v quotedSimpleCommand '%q ' "$@"
		    wcdoArgs+=("${shellCommandWcdoArgs[@]}" --command "${quotedSimpleCommand# }")
		fi
		;;
	    wips-sh)
		# Synthesized new command.
		shift
		typeset -a wipsArgs=()
		while [ $# -gt 0 ] && [[ "$1" =~ ^[+-][[:alpha:]]+$ ]]
		do
		    wipsArgs+=("$1"); shift
		done
		quotedWipsArgs=; [ ${#wipsArgs[@]} -gt 0 ] && printf -v quotedWipsArgs ' %q' "${wipsArgs[@]}"
		wcdoArgs+=(--predicate-command "git wips --quiet${quotedWipsArgs}")
		if [ $# -eq 0 ]; then
		    wcdoArgs+=("${shellInteractiveWcdoArgs[@]}" --command "git wips${quotedWipsArgs} && $quotedShell -i")
		    echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		else
		    printf -v quotedSimpleCommand '%q ' "$@"
		    wcdoArgs+=("${shellCommandWcdoArgs[@]}" --command "${quotedSimpleCommand# }")
		fi
		;;
	    uprogress-sh)
		# Synthesized new command.
		shift
		typeset -a wipsArgs=()
		while [ $# -gt 0 ] && [[ "$1" =~ ^[+-][[:alpha:]]+$ ]]
		do
		    wipsArgs+=("$1"); shift
		done
		quotedWipsArgs=; [ ${#wipsArgs[@]} -gt 0 ] && printf -v quotedWipsArgs ' %q' "${wipsArgs[@]}"
		wcdoArgs+=(--predicate-command "git-existsremote upstream && git-progresswips --quiet${quotedWipsArgs}")
		if [ $# -eq 0 ]; then
		    wcdoArgs+=("${shellInteractiveWcdoArgs[@]}" --command "git-progresswips${quotedWipsArgs} && $quotedShell -i")
		    echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		else
		    printf -v quotedSimpleCommand '%q ' "$@"
		    wcdoArgs+=("${shellCommandWcdoArgs[@]}" --command "${quotedSimpleCommand# }")
		fi
		;;
	    fetchdate)
		# Synthesized new command.
		shift
		typeset -a fetchDateFormatArgs=()
		typeset -a fetchDateMessageArgs=(--message 'Last fetched')
		typeset -a fetchDateAgeArgs=()
		while [ $# -ne 0 ]
		do
		    case "$1" in
			--absolute|-a|--epoch)	fetchDateFormatArgs+=("$1"); shift;;
			--message|-m)		fetchDateMessageArgs+=("$1" "$2"); shift; shift;;
			*)			fetchDateAgeArgs+=("$1"); shift;;
		    esac
		done
		if [ ${#fetchDateAgeArgs[@]} -gt 0 ]; then
		    printf -v quotedFetchDateAgeArgs '%q ' "${fetchDateAgeArgs[@]}"
		    wcdoArgs+=(--predicate-command "git-fetchdate ${quotedFetchDateAgeArgs% }")
		fi
		wcdoArgs+=(--no-git-color)
		args=(fetchdate "${fetchDateMessageArgs[@]}" "${fetchDateFormatArgs[@]}")
		;;
	    ufetch)
		# Synthesized new command.
		shift
		wcdoArgs+=(--predicate-command 'git-existsremote upstream')
		args=(ufetchonly-hushed "$@")
		;;
	    uprogress)
		# Synthesized new command.
		shift
		wcdoArgs+=(--predicate-command 'git-existsremote upstream')
		args=(progresswips "$@")
		;;
	    wips)
		# Succeed if a single working copy has WIP.
		wcdoArgs+=(--single-success)
		args=("$@")
		;;
	    shell)
		wcdoArgs+=("${shellInteractiveWcdoArgs[@]}")
		# Succeed if a single working copy has WIP.
		wcdoArgs+=(--single-success)
		echo "Note: To abort the iteration of $GIT_WCDOEXTENSIONS_WHAT, use \"exit 126\"."
		args=("$@")
		;;
	    browse|ci-status|compare|delete|pull-request|fork|release|sync)
		wcdoArgs+=(--single-success)
		# These hub commands need a remote.
		wcdoArgs+=(--predicate-command git-existsremote)
		args=("$@")
		;;
	    cr|crrecent|crstats|issue|pr|prtitle|reviews)
		wcdoArgs+=(--single-success)
		# These hub commands need a remote.
		if [ "$GIT_WCDOEXTENSIONS_EXCLUDE_FORKS" ]; then
		    # This setting indicates that I only care about my own projects,
		    # not my forks of other projects.
		    wcdoArgs+=(--predicate-command 'git-existsremote origin && ! git-existsremote upstream')
		else
		    wcdoArgs+=(--predicate-command git-existsremote)
		fi
		args=("$@")
		;;
	    labels)
		# This hub command needs a remote.
		if [ "$GIT_WCDOEXTENSIONS_EXCLUDE_FORKS" ]; then
		    # This setting indicates that I only care about my own projects,
		    # not my forks of other projects.
		    wcdoArgs+=(--predicate-command 'git-existsremote origin && ! git-existsremote upstream')
		else
		    wcdoArgs+=(--predicate-command git-existsremote)
		fi
		args=("$@")
		;;
	    create)
		wcdoArgs+=(--single-success)
		# This hub command (mostly) only applies to repos without a remote.
		wcdoArgs+=(--predicate-command '! git-existsremote')
		args=("$@")
		;;
	    countsleaderboard*)
		# Synthesized new command.

		# Translate e.g. countsleaderboardmine to "git countsmine".
		# This way, all filters supplied by my various variants can be used.
		countCommand="counts${1#countsleaderboard}"; shift
		countsleaderboardExtension --unique "$countCommand" "$@"
		;;
	# Synthesized new command variants of existing commands that support appended
	# filters (like *mine).
	    counts*)
		countCommand="count${1#counts}"; shift
		repodoLogonlyStdinExtension --unique git-count "$countCommand" "$@"
		;;
	    countmaxdaycommitsall*)
		countCommand="countmaxdaycommits${1#countmaxdaycommitsall}"; shift
		repodoLogonlyStdinExtension --unique git-countmaxdaycommits "$countCommand" "$@"
		;;
	    commitsperdayall*)
		countCommand="commitsperday${1#commitsperdayall}"; shift
		repodoLogonlyStdinExtension --unique git-commitsperday "$countCommand" "$@"
		;;
	    commitages)
		shift
		repodoLogonlyStdinExtension --unique git-commitage commitage "$@"
		;;
	    @(who|*)@(when|first|last)all?(st|i|I|samefiles))
		whowhenCommand="${1/all/}"; shift
		repodoLogonlyStdinExtension --unique "git-wrapper $whowhenCommand" "$whowhenCommand" "$@"
		;;
	    commit@(keyword|taskid)tallies*)
		tallyCommand="${1%tallies*}tally"; logonlyCommand="${1/tallies/tally}"; shift
		repodoLogonlyStdinExtension --unique "git-$tallyCommand" "$logonlyCommand" "$@"
		;;
	    churnall*)
		logonlyCommand="churn${1#churnall}"; shift
		repodoLogonlyStdinExtension --unique git-churn "$logonlyCommand" "$@"
		;;
	    activityall*)
		activityCommand="${1/all/}"; shift
		repodoLogonlyStdinExtension --unique "git-wrapper $activityCommand" "$activityCommand" "$@"
		;;
	    logs-distribution*)
		logDistributionCommand="logdistribution${1#logs-distribution}"; shift
		repodoLogonlyStdinExtension --unique git-logdistribution "$logDistributionCommand" "$@"
		;;
	    turmoilall*)
		logonlyCommand="turmoil${1#turmoilall}"; shift
		repodoLogonlyStdinExtension --unique git-turmoil "$logonlyCommand" "$@"
		;;
	    br-lifetimesbyeach)
		shift
		byEachCommandExtension GIT_BRLIFETIMESBYEACH git-brlifetimesbyeach br-lifetimes "$@"
		;;
	    br-lifetimes*over*)
		brLifetimesCommand="git-wrapper br${1#br-}"; shift
		overtimeCommandExtension GIT_BRLIFETIMESOVERTIME "$brLifetimesCommand" br-lifetimes "$@"
		;;
	    br-lifetimes*)
		brLifetimesCommand="brlifetimes${1#br-lifetimes}"; shift
		repodoLogonlyStdinExtension --skip-contained git-brlifetimes "$brLifetimesCommand" "$@"
		;;
	    logs-msgstatbyeach)
		shift
		byEachCommandExtension GIT_LOGMSGSTATBYEACH git-logmsgstatbyeach logs-msgstat "$@"
		;;
	    logs-msgstat*over*)
		logMsgStatCommand="git-wrapper log${1#logs-}"; shift
		overtimeCommandExtension GIT_LOGMSGSTATOVERTIME "$logMsgStatCommand" logs-msgstat "$@"
		;;
	    logs-msgstat*)
		logsMsgStatCommand="logmsgstat${1#logs-msgstat}"; shift
		repodoLogonlyStdinExtension --unique git-logmsgstat "$logsMsgStatCommand" "$@"
		;;
	    logs-sizestatbyeach)
		shift
		byEachCommandExtension GIT_LOGSIZESTATBYEACH git-logsizestatbyeach logs-sizestat "$@"
		;;
	    logs-sizestat*over*)
		logSizeStatCommand="git-wrapper log${1#logs-}"; shift
		overtimeCommandExtension GIT_LOGSIZESTATOVERTIME "$logSizeStatCommand" logs-sizestat "$@"
		;;
	    logs-sizestat*)
		logsSizeStatCommand="logsizestat${1#logs-sizestat}"; shift
		repodoLogonlyStdinExtension --unique git-logsizestat "$logsSizeStatCommand" "$@"
		;;
	    prs-reviewdurationbyeach)
		shift
		wcdoArgs+=(--predicate-command 'git-existsremote')
		byEachCommandExtension HUB_PRREVIEWDURATIONBYEACH hub-prreviewdurationbyeach prs-reviewduration "$@"
		;;
	    prs-reviewduration*over*)
		prReviewDurationCommand="hub-wrapper pr${1#prs-}"; shift
		overtimeCommandExtension HUB_PRREVIEWDURATIONOVERTIME "$prReviewDurationCommand" prs-reviewduration "$@"
		;;
	    prs-reviewduration*)
		wcdoArgs+=(--predicate-command 'git-existsremote')
		hubPrreviewdurationCommand="prreviewduration${1#prs-reviewduration}"; shift
		logonlyStdinExtension hub-prreviewduration "$hubPrreviewdurationCommand" "$@"
		;;
	    *)
		if git-br-variants --bare |  grep --quiet --fixed-strings --line-regexp "$1"; then
		    case "$2" in
			countsleaderboard*)
			    # Synthesized new command.
			    countCommand="$1 counts${2#countsleaderboard}"; shift; shift
			    countsleaderboardExtension --unique "$countCommand" "$@"
			    set --
			    ;;
		    # Synthesized new command variants of existing commands that support appended
		    # filters (like *mine).
			counts*)
			    countCommand="$1 count${2#counts}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-count "$countCommand" "$@"
			    set --
			    ;;
			countmaxdaycommitsall*)
			    countCommand="$1 countmaxdaycommits${2#countmaxdaycommitsall}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-countmaxdaycommits "$countCommand" "$@"
			    set --
			    ;;
			commitsperdayall*)
			    countCommand="$1 commitsperday${2#commitsperdayall}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-commitsperday "$countCommand" "$@"
			    set --
			    ;;
			commitages)
			    countCommand="$1 commitage"; shift; shift
			    repodoLogonlyStdinExtension --unique git-commitage "$countCommand" "$@"
			    set --
			    ;;
			@(who|*)@(when|first|last)all?(st|i|I|samefiles))
			    tallyCommand="${2/all/}"; logonlyCommand="$1 $tallyCommand"; shift; shift
			    repodoLogonlyStdinExtension --unique "git-wrapper $tallyCommand" "$logonlyCommand" "$@"
			    set --
			    ;;
			commit@(keyword|taskid)tallies*)
			    tallyCommand="${2%tallies*}tally"; logonlyCommand="$1 ${2/tallies/tally}"; shift; shift
			    repodoLogonlyStdinExtension --unique "git-$tallyCommand" "$logonlyCommand" "$@"
			    ;;
			churnall*)
			    logonlyCommand="$1 churn${2#churnall}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-churn "$logonlyCommand" "$@"
			    set --
			    ;;
			activityall*)
			    tallyCommand="${2/all/}"; logonlyCommand="$1 $tallyCommand"; shift; shift
			    repodoLogonlyStdinExtension --unique "git-wrapper $tallyCommand" "$logonlyCommand" "$@"
			    set --
			    ;;
			logs-distribution*)
			    logDistributionCommand="$1 logdistribution${2#logs-distribution}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-logdistribution "$logDistributionCommand" "$@"
			    set --
			    ;;
			turmoilall*)
			    logonlyCommand="$1 turmoil${2#turmoilall}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-turmoil "$logonlyCommand" "$@"
			    set --
			    ;;
			br-lifetimesbyeach)
			    brLifetimesSynthesizedCommand="$1 br-lifetimes"; shift; shift
			    byEachCommandExtension GIT_BRLIFETIMESBYEACH git-brlifetimesbyeach "$brLifetimesSynthesizedCommand" "$@"
			    ;;
			br-lifetimes*over*)
			    brLifetimesCommand="git-wrapper br${2#br-}"
			    brLifetimesSynthesizedCommand="$1 br-lifetimes"
			    shift; shift
			    overtimeCommandExtension GIT_BRLIFETIMESOVERTIME "$brLifetimesCommand" "$brLifetimesSynthesizedCommand" "$@"
			    ;;
			br-lifetimes*)
			    brLifetimesCommand="$1 brlifetimes${2#br-lifetimes}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-brlifetimes "$brLifetimesCommand" "$@"
			    set --
			    ;;
			logs-msgstatbyeach)
			    logMsgStatSynthesizedCommand="$1 logs-msgstat"; shift; shift
			    byEachCommandExtension GIT_LOGMSGSTATBYEACH git-logmsgstatbyeach "$logMsgStatSynthesizedCommand" "$@"
			    ;;
			logs-msgstat*over*)
			    logMsgStatCommand="git-wrapper log${2#logs-}"
			    logMsgStatSynthesizedCommand="$1 logs-msgstat"
			    shift; shift
			    overtimeCommandExtension GIT_LOGMSGSTATOVERTIME "$logMsgStatCommand" "$logMsgStatSynthesizedCommand" "$@"
			    ;;
			logs-msgstat*)
			    logsMsgStatCommand="$1 logmsgstat${2#logs-msgstat}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-logmsgstat "$logsMsgStatCommand" "$@"
			    set --
			    ;;
			logs-sizestatbyeach)
			    logSizeStatSynthesizedCommand="$1 logs-sizestat"; shift; shift
			    byEachCommandExtension GIT_LOGSIZESTATBYEACH git-logsizestatbyeach "$logSizeStatSynthesizedCommand" "$@"
			    ;;
			logs-sizestat*over*)
			    logSizeStatCommand="git-wrapper log${2#logs-}"
			    logSizeStatSynthesizedCommand="$1 logs-sizestat"
			    shift; shift
			    overtimeCommandExtension GIT_LOGSIZESTATOVERTIME "$logSizeStatCommand" "$logSizeStatSynthesizedCommand" "$@"
			    ;;
			logs-sizestat*)
			    logsSizeStatCommand="$1 logsizestat${2#logs-sizestat}"; shift; shift
			    repodoLogonlyStdinExtension --unique git-logsizestat "$logsSizeStatCommand" "$@"
			    set --
			    ;;
			# no br-variant form of prs-reviewdurationbyeach
			# no br-variant form of prs-reviewduration*
		    esac
		fi

		args+=("$@")
		;;
	esac
    else
	args+=("$@")
    fi
}

executeCommand()
{
    if [ ${#accumulationCommand[@]} -eq 0 ]; then
	exec "${GIT_WCDOEXTENSIONS_CORE:-$GIT_WCDOEXTENSIONS_WRAPPEE}" "${wcdoCommandArgs[@]}" "${wcdoArgs[@]}" "${dashdashArgs[@]}" "${args[@]}"
    else
	"${GIT_WCDOEXTENSIONS_CORE:-$GIT_WCDOEXTENSIONS_WRAPPEE}" "${wcdoCommandArgs[@]}" "${wcdoArgs[@]}" "${dashdashArgs[@]}" "${args[@]}" | "${accumulationCommand[@]}"
    fi
}
