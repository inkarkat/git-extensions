#!/bin/bash source-this-script
shopt -qs extglob

: ${GIT_REFDOEXTENSIONS_WRAPPEE:?}   # The command that uses the extensions.
# GIT_REFDOEXTENSIONS_CORE   # The core command that is being wrapped and will finally execute. Defaults to $GIT_REFDOEXTENSIONS_WRAPPEE.
: ${GIT_REFDO_WHAT:=revisions}

printExtendedUsage()
{
    local wrapper="$GIT_REFDOEXTENSIONS_WRAPPER"; [ -n "$wrapper" ] || wrapper="$(basename "$1")"
    local splitPattern='/^Note:/'
    "$GIT_REFDOEXTENSIONS_WRAPPEE" --help 2>&1 | sed \
	-e "${splitPattern},\$d" \
	-e '/^Usage:$/N' -e '/\(^\|\n\)Usage: */{ s/\(^\|\n\)\(Usage: *\)\?\([^ ]\+ \)*'"${GIT_REFDOEXTENSIONS_WRAPPEE} /\\1\\2${wrapper}"' /; }'
    local what="$GIT_REFDO_WHAT"
    cat <<HELPTEXT

Supports the following special commands and options:
    [branch-range] counts* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Count and add up the amount of commits in
			    $what that fall into
			    the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] countmaxdaycommitsall* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Determine the maximum number of commits in a day in
			    $what that fall into
			    the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] commitsperdayall* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Determine the average number of commits in a day in
			    $what that fall into
			    the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] commitages [COMMITAGE-ARGS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Calculate / test the age (time of commit) of the
			    commits in $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
    [branch-range] (who(when|first|last)all|*(when|first|last)all)(|st|i|I|samefiles) [WHOWHEN-ARGS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Show the earliest and/or latest commit dates by name
			    of the commits in $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
    [branch-range] countsleaderboard* [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    List $what
			    ordered by the amount of commits in the logged range
			    (omitting those without any commits).
			    [branch-range] is td, year, etc.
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
			    $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] activityall* [ACTIVITY-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Show sorted number of changes per file in
			    $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] logs-distribution* [LOGDISTRIBUTION-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Print the distribution of the number of commits in
			    $what that fall into
			    the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] turmoilall* [TURMOIL-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    Sorted Git log starting with the entries having the
			    most changes in $what
			    that fall into the logged range.
			    [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] br-lifetimes* [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] br-lifetimesbyeach [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches for each user in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
    [branch-range] br-lifetimes*over{time,weeks,months,years} [BRLIFETIMES-OPTIONS ...] [<log-options>] [<revision-range>]
			    One-line lifetime, number of commits, commit range,
			    author, date, tags and commit summary of merged
			    branches staggered for date ranges in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
    [branch-range] logs-msgstat* [LOGMSGSTAT-OPTIONS ...] [<log-options>] [<revision-range>] [[--] <pathspec>...]
			    One-line statistics about the size of commit
			    messages (excluding trailers and quoted parts) in
			    $what [that happened in
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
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
			    the logged range]. [branch-range] is td, year, etc.
			    * stands for any filter (mine, team, ...)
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
HELPTEXT
    [ "$GIT_REFDOEXTENSIONS_ADDITIONAL_EXTENSIONS" ] && printf '%s\n' "$GIT_REFDOEXTENSIONS_ADDITIONAL_EXTENSIONS"
    "$GIT_REFDOEXTENSIONS_WRAPPEE" --help 2>&1 | sed -e "${splitPattern}p" -e "1,${splitPattern}d"
}

logonlyStdinExtension()
{
    local refdoAdditionalArgs="${1?}"; shift
    local stdinCommand="${1:?}"; shift
    local logonlyGitCommand="${1:?}"; shift
    # Supply any arguments both to the command that gets iterated over, and to the
    # command that accumulates and reports the data (it will ignore the log
    # options).
    refdoArgs+=(--no-header --no-git-color --separate-errors $refdoAdditionalArgs)
    args=($logonlyGitCommand --log-only "${GIT_REFDO_REVISION_MARKER:-{\}}" "$@")
    accumulationCommand=($stdinCommand --stdin "$@")
}

countsleaderboardExtension()
{
    local refdoAdditionalArgs="${1?}"; shift
    local countCommand="${1:?}"; shift
    export HEADER_ALWAYS_NEWLINE=t HEADER_COLON=$'\t' HEADER_NEWLINE='' HEADER_SEPARATOR='' # Tab-separated single line header format for postprocessing.
    refdoArgs+=(--no-git-color --separate-errors $refdoAdditionalArgs)
    args+=($countCommand --skip-empty "${GIT_REFDO_REVISION_MARKER:-{\}}" "$@")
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
    local refdoAdditionalArgs="${1?}"; shift
    local aggregateCommandConfigVarPrefix="${1:?}"; shift
    local byEachCommand="${1:?}"; shift
    local scopedAndFilteredByEachCommand="${1:?}"; shift
    local refdoCommand="$(basename -- "$0")"; refdoCommand="${refdoCommand#git-}"
    refdoArgs+=(--no-header --no-git-color --separate-errors $refdoAdditionalArgs)
    local quotedRefdoCommand; printf -v quotedRefdoCommand '%q ' "$refdoCommand" "${refdoArgs[@]}" "${args[@]}"

    # The current refdo-command needs to be injected into
    # git-segregated-user-command to obtain all users found in all revisions, and
    # into $byEachCommand to iterate over all revisions (for each user).
    eval "export ${aggregateCommandConfigVarPrefix}_AGGREGATE_COMMAND=\"\${quotedRefdoCommand}\${scopedAndFilteredByEachCommand}\""
    GIT_SEGREGATEDUSERCOMMAND_AGGREGATE_COMMAND="${quotedRefdoCommand}" \
    GIT_SEGREGATEDUSERCOMMAND_SOURCE_ARGS="${GIT_REFDO_REVISION_MARKER:-{\}}" \
	exec $byEachCommand "$@"
    # The exec aborts the original execution here, but that's fine as we'll be
    # invoked repeatedly for each user.
}

overtimeCommandExtension()
{
    local aggregateCommandConfigVarPrefix="${1:?}"; shift
    local overtimeCommand="${1:?}"; shift
    local scopedAndFilteredOvertimeCommand="${1:?}"; shift
    local refdoCommand="$(basename -- "$0")"; refdoCommand="${refdoCommand#git-}"
    local quotedRefdoCommand; printf -v quotedRefdoCommand '%q ' "$refdoCommand" --no-header --no-git-color --separate-errors "${refdoArgs[@]}" "${args[@]}"

    # The current refdo-command needs to be injected into $overtimeCommand to
    # iterate over all revisions (for each date range). Unlike
    # byEachCommandExtension(), we don't need to obtain users across all revisions
    # here; the date ranges are the same everywhere.
    eval "export ${aggregateCommandConfigVarPrefix}_AGGREGATE_COMMAND=\"\${quotedRefdoCommand}\${scopedAndFilteredOvertimeCommand}\""
    exec $overtimeCommand "$@"
    # The exec aborts the original execution here, but that's fine as we'll be
    # invoked repeatedly for each user.
}

typeset -a refdoArgs=()
typeset -a args=()
typeset -a accumulationCommand=()

parseCommand()
{
    local isWrapper=
    while [ $# -ne 0 ]
    do
	${DEBUG:+debuglogf 'Parsing %s' "$1"}
	case "$1" in
	    --help|-h|-\?)  shift; printExtendedUsage "$0"; exit 0;;
	    --)		    break;;

	    # Workaround: --wrapper-exec changes the parsing of the following arguments, but
	    # because the understands protocol launches a new instance for each argument,
	    # the state gets lost. Duplicate the state machine here, and pass in the current
	    # state.
	    --wrapper-exec) isWrapper=t;;&
	    --command|-c)   isWrapper=;;&
	    --exec)	    isWrapper=;;&
	    -*)		    if argCount=$(GIT_REFDO_IS_WRAPPER=$isWrapper "${GIT_REFDOEXTENSIONS_CORE:-$GIT_REFDOEXTENSIONS_WRAPPEE}" --understands "$@"); then
				refdoArgs+=("${@:1:argCount}")
				shift $argCount
			    elif [ $? -eq 2 ]; then
				exit 2
			    else
				{ echo "ERROR: Unknown option \"$1\"!"; echo; printExtendedUsage "$0"; } >&2; exit 2
			    fi
			    ;;
	    *)		    break;;
	esac
    done

    ${DEBUG:+dump-args --on-debug -- "$@"}
    if [ $# -eq 0 ]; then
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
	    countsleaderboard*)
		# Synthesized new command.

		# Translate e.g. countsleaderboardmine to "git countmine".
		# This way, all filters supplied by my various variants can be used.
		countCommand="count${1#countsleaderboard}"; shift
		countsleaderboardExtension --unique "$countCommand" "$@"
		;;
	# Synthesized new command variants of existing commands that support appended
	# filters (like *mine).
	    counts*)
		countCommand="count${1#counts}"; shift
		logonlyStdinExtension --unique git-count "$countCommand" "$@"
		;;
	    countmaxdaycommitsall*)
		countCommand="countmaxdaycommits${1#countmaxdaycommitsall}"; shift
		logonlyStdinExtension --unique git-countmaxdaycommits "$countCommand" "$@"
		;;
	    commitsperdayall*)
		countCommand="commitsperday${1#commitsperdayall}"; shift
		logonlyStdinExtension --unique git-commitsperday "$countCommand" "$@"
		;;
	    commitages)
		shift
		logonlyStdinExtension --unique git-commitage commitage "$@"
		;;
	    @(who|*)@(when|first|last)all?(st|i|I|samefiles))
		whowhenCommand="${1/all/}"; shift
		logonlyStdinExtension --unique "git-wrapper $whowhenCommand" "$whowhenCommand" "$@"
		;;
	    commit@(keyword|taskid)tallies*)
		logonlyCommand="${1/tallies/tally}"; tallyCommand="${1%tallies*}tally"; shift
		logonlyStdinExtension --unique "git-$tallyCommand" "$logonlyCommand" "$@"
		;;
	    churnall*)
		logonlyCommand="churn${1#churnall}"; shift
		logonlyStdinExtension --unique git-churn "$logonlyCommand" "$@"
		;;
	    activityall*)
		activityCommand="${1/all/}"; shift
		logonlyStdinExtension --unique "git-wrapper $activityCommand" "$activityCommand" "$@"
		;;
	    logs-distribution*)
		logDistributionCommand="logdistribution${1#logs-distribution}"; shift
		logonlyStdinExtension --unique git-logdistribution "$logDistributionCommand" "$@"
		;;
	    turmoilall*)
		logonlyCommand="turmoil${1#turmoilall}"; shift
		logonlyStdinExtension --unique git-turmoil "$logonlyCommand" "$@"
		;;
	    br-lifetimesbyeach)
		shift
		byEachCommandExtension --skip-contained GIT_BRLIFETIMESBYEACH git-brlifetimesbyeach br-lifetimes "$@"
		;;
	    br-lifetimes*over*)
		brLifetimesCommand="git-wrapper br${1#br-}"; shift
		overtimeCommandExtension GIT_BRLIFETIMESOVERTIME "$brLifetimesCommand" br-lifetimes "$@"
		;;
	    br-lifetimes*)
		brLifetimesCommand="brlifetimes${1#br-lifetimes}"; shift
		logonlyStdinExtension --skip-contained git-brlifetimes "$brLifetimesCommand" "$@"
		;;
	    logs-msgstatbyeach)
		shift
		byEachCommandExtension --unique GIT_LOGMSGSTATBYEACH git-logmsgstatbyeach logs-msgstat "$@"
		;;
	    logs-msgstat*over*)
		logMsgStatCommand="git-wrapper log${1#logs-}"; shift
		overtimeCommandExtension GIT_LOGMSGSTATOVERTIME "$logMsgStatCommand" logs-msgstat "$@"
		;;
	    logs-msgstat*)
		logsMsgStatCommand="logmsgstat${1#logs-msgstat}"; shift
		logonlyStdinExtension --unique git-logmsgstat "$logsMsgStatCommand" "$@"
		;;
	    logs-sizestatbyeach)
		shift
		byEachCommandExtension --unique GIT_LOGSIZESTATBYEACH git-logsizestatbyeach logs-sizestat "$@"
		;;
	    logs-sizestat*over*)
		logSizeStatCommand="git-wrapper log${1#logs-}"; shift
		overtimeCommandExtension GIT_LOGSIZESTATOVERTIME "$logSizeStatCommand" logs-sizestat "$@"
		;;
	    logs-sizestat*)
		logsSizeStatCommand="logsizestat${1#logs-sizestat}"; shift
		logonlyStdinExtension --unique git-logsizestat "$logsSizeStatCommand" "$@"
		;;
	    *)
		if git-br-variants --bare |  grep --quiet --fixed-strings --line-regexp "$1"; then
		    case "$2" in
			countsleaderboard*)
			    # Synthesized new command.
			    countCommand="$1 count${2#countsleaderboard}"; shift; shift
			    countsleaderboardExtension --unique "$countCommand" "$@"
			    set --
			    ;;
		    # Synthesized new command variants of existing commands that support appended
		    # filters (like *mine).
			counts*)
			    countCommand="$1 count${2#counts}"; shift; shift
			    logonlyStdinExtension --unique git-count "$countCommand" "$@"
			    set --
			    ;;
			countmaxdaycommitsall*)
			    countCommand="$1 countmaxdaycommits${2#countmaxdaycommitsall}"; shift; shift
			    logonlyStdinExtension --unique git-countmaxdaycommits "$countCommand" "$@"
			    set --
			    ;;
			commitsperdayall*)
			    countCommand="$1 commitsperday${2#commitsperdayall}"; shift; shift
			    logonlyStdinExtension --unique git-commitsperday "$countCommand" "$@"
			    set --
			    ;;
			commitages)
			    countCommand="$1 commitage"; shift; shift
			    logonlyStdinExtension --unique git-commitage "$countCommand" "$@"
			    set --
			    ;;
			@(who|*)@(when|first|last)all?(st|i|I|samefiles))
			    tallyCommand="${2/all/}"; logonlyCommand="$1 $tallyCommand"; shift; shift
			    logonlyStdinExtension --unique "git-wrapper $tallyCommand" "$logonlyCommand" "$@"
			    set --
			    ;;
			commit@(keyword|taskid)tallies*)
			    tallyCommand="${2%tallies*}tally"; logonlyCommand="$1 ${2/tallies/tally}"; shift; shift
			    logonlyStdinExtension --unique "git-$tallyCommand" "$logonlyCommand" "$@"
			    ;;
			churnall*)
			    logonlyCommand="$1 churn${2#churnall}"; shift; shift
			    logonlyStdinExtension --unique git-churn "$logonlyCommand" "$@"
			    set --
			    ;;
			activityall*)
			    tallyCommand="${2/all/}"; logonlyCommand="$1 $tallyCommand"; shift; shift
			    logonlyStdinExtension --unique "git-wrapper $tallyCommand" "$logonlyCommand" "$@"
			    set --
			    ;;
			logs-distribution*)
			    logDistributionCommand="$1 logdistribution${2#logs-distribution}"; shift; shift
			    logonlyStdinExtension --unique git-logdistribution "$logDistributionCommand" "$@"
			    set --
			    ;;
			turmoilall*)
			    logonlyCommand="$1 turmoil${2#turmoilall}"; shift; shift
			    logonlyStdinExtension --unique git-turmoil "$logonlyCommand" "$@"
			    set --
			    ;;
			br-lifetimesbyeach)
			    brLifetimesSynthesizedCommand="$1 br-lifetimes"; shift; shift
			    byEachCommandExtension --unique GIT_BRLIFETIMESBYEACH git-brlifetimesbyeach "$brLifetimesSynthesizedCommand" "$@"
			    ;;
			br-lifetimes*over*)
			    brLifetimesCommand="git-wrapper br${2#br-}"
			    brLifetimesSynthesizedCommand="$1 br-lifetimes"
			    shift; shift
			    overtimeCommandExtension GIT_BRLIFETIMESOVERTIME "$brLifetimesCommand" "$brLifetimesSynthesizedCommand" "$@"
			    ;;
			br-lifetimes*)
			    brLifetimesCommand="$1 brlifetimes${2#br-lifetimes}"; shift; shift
			    logonlyStdinExtension --unique git-brlifetimes "$brLifetimesCommand" "$@"
			    set --
			    ;;
			logs-msgstatbyeach)
			    logMsgStatSynthesizedCommand="$1 logs-msgstat"; shift; shift
			    byEachCommandExtension --unique GIT_LOGMSGSTATBYEACH git-logmsgstatbyeach "$logMsgStatSynthesizedCommand" "$@"
			    ;;
			logs-msgstat*over*)
			    logMsgStatCommand="git-wrapper log${2#logs-}"
			    logMsgStatSynthesizedCommand="$1 logs-msgstat"
			    shift; shift
			    overtimeCommandExtension GIT_LOGMSGSTATOVERTIME "$logMsgStatCommand" "$logMsgStatSynthesizedCommand" "$@"
			    ;;
			logs-msgstat*)
			    logsMsgStatCommand="$1 logmsgstat${2#logs-msgstat}"; shift; shift
			    logonlyStdinExtension --unique git-logmsgstat "$logsMsgStatCommand" "$@"
			    set --
			    ;;
			logs-sizestatbyeach)
			    logSizeStatSynthesizedCommand="$1 logs-sizestat"; shift; shift
			    byEachCommandExtension --unique GIT_LOGSIZESTATBYEACH git-logsizestatbyeach "$logSizeStatSynthesizedCommand" "$@"
			    ;;
			logs-sizestat*over*)
			    logSizeStatCommand="git-wrapper log${2#logs-}"
			    logSizeStatSynthesizedCommand="$1 logs-sizestat"
			    shift; shift
			    overtimeCommandExtension GIT_LOGSIZESTATOVERTIME "$logSizeStatCommand" "$logSizeStatSynthesizedCommand" "$@"
			    ;;
			logs-sizestat*)
			    logsSizeStatCommand="$1 logsizestat${2#logs-sizestat}"; shift; shift
			    logonlyStdinExtension --unique git-logsizestat "$logsSizeStatCommand" "$@"
			    set --
			    ;;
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
	exec "${GIT_REFDOEXTENSIONS_CORE:-$GIT_REFDOEXTENSIONS_WRAPPEE}" "${refdoArgs[@]}" "${args[@]}"
    else
	"${GIT_REFDOEXTENSIONS_CORE:-$GIT_REFDOEXTENSIONS_WRAPPEE}" "${refdoArgs[@]}" "${args[@]}" | "${accumulationCommand[@]}"
    fi
}
