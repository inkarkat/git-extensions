#!/bin/bash source-this-script
# shellcheck disable=SC2145
shopt -qs extglob

: ${GIT_AGGREGATERANGEVARIANT_DEFAULT_COMMAND=${GIT_REVRANGE_DEFAULT_COMMAND:-lg}}

readonly scriptName="$(basename -- "$0")"
readonly scope="${scriptName#git-}"
: ${scopeArgs=-b|--branch BRANCH}
: ${scopeFinalArgs=}
typeset -a argsForLogScopeCommands=("${scopeCommandLogArgs[@]}")

printUsage()
{
    cat <<HELPTEXT
Covers ${scopeWhat:?}.
HELPTEXT
    echo
    printf 'Usage: %q %s\n' "$(basename "$1")" "GIT-COMMAND ${scopeArgsOverride:-[...] ${scopeArgs:+[}${scopeArgs}${scopeArgs:+]}${scopeAdditionalArgs:+ }${scopeAdditionalArgs}${scopeArgs:+ [...] }${scopeFinalArgs}${scopeFinalArgs:+ }}${scopeArgsOverride:+ }[-?|-h|--help]"
}

typeset -a colorArg=()
case "$1" in
    --help|-h|-\?)	shift; printUsage "$0"; exit 0;;
    --no-color|--color=*)
			colorArg=("$1"); shift;;
    --color)		colorArg=("$1" "$2"); shift; shift;;
esac

aggregateWithRangeCommand()
{
    local gitCommand="${1:?}"; shift
    $EXEC git-"${scopeCommand[@]}" "${argsForLogScopeCommands[@]}" -2 "$gitCommand" RANGE \; "$@"
}

withAggregateSelectedFiles()
{
    # FIXME: Extract FILE arguments and pass them to the source command.
    GIT_SELECTED_COMMAND_DEFAULT_FILES="GIT_REVRANGE_SEPARATE_ERRORS=t git-$scope files${aggregateFilesSuffix} --no-header 2>/dev/null | sort --unique" \
	$EXEC git-selected-command "$@"
}

withAggregateFiles()
{
    local filesCommandArg="${1?}"; shift
    # FIXME: Extract FILE arguments and pass them to the source command.
    GIT_FILESCOMMAND_COMMAND_JOINER='|' \
    GIT_REVRANGE_SEPARATE_ERRORS=t  \
    $EXEC git-files-command \
	$filesCommandArg \
	--source-exec $scope files --no-header \; \
	--source-exec sort --unique \; \
	"$@"
}

withAggregateCommit()
{
    # FIXME: Extract FILE arguments and pass them to the source command.
    GIT_SELECTEDCOMMIT_NO_MANDATORY_RANGE=t \
    GIT_SELECTEDCOMMIT_COMMITS="GIT_REVRANGE_SEPARATE_ERRORS=t git-$scope log {} --no-header 2>/dev/null | uniqueStable" \
	$EXEC git-selectedcommit-command "$@"
}

withAggregateCommitWithLastArg()
{
    local logCommand="${1:?}"; shift
    local quotedLastArg=; [ $# -gt 0 ] && printf -v quotedLastArg %q "${!#}"
    [ $# -eq 0 ] || set -- "${@:1:$(($#-1))}"
    # FIXME: Extract FILE arguments and pass them to the source command.
    GIT_SELECTEDCOMMIT_NO_MANDATORY_RANGE=t \
    GIT_SELECTEDCOMMIT_COMMITS="GIT_REVRANGE_SEPARATE_ERRORS=t git-$scope $logCommand {} --no-header $quotedLastArg 2>/dev/null | uniqueStable" \
	$EXEC git-selectedcommit-command "$@"
}

othersCommand()
{
    typeset -a inversionArg=(); [[ "$gitCommand" =~ exceptby$ ]] && inversionArg=(--invert-authors)
    $EXEC git-dashdash-default-command --with-files : authors-command "${inversionArg[@]}" --keep-position "${scopeCommand[@]}" "${argsForLogScopeCommands[@]}" "${scopeCommandLastArgs[@]}" -3 "${gitCommand%%?(except)by}" AUTHORS RANGE : \; "$@"
}

: ${EXEC:=exec}
if [ $# -lt ${#scopeMandatoryArgs[@]} ]; then
    printf >&2 'ERROR: Required arguments missing: %s\n' "${scopeMandatoryArgs[*]}"
    exit 2
elif [ $# -eq ${#scopeMandatoryArgs[@]} ]; then
    gitCommand="$GIT_AGGREGATERANGEVARIANT_DEFAULT_COMMAND"
else
    gitCommand="${1:?}"; shift
fi
set -- "${colorArg[@]}" "$@"

case "$gitCommand" in
    ds)
	quotedArgs=; [ $# -eq 0 ] || printf -v quotedArgs ' %q' "$@"
	withAggregateSelectedFiles "$scope d${quotedArgs}";;
    dss)
	withAggregateCommit --single-only dp "$@";;

    @(files|submodules)?(except)by)
	gitCommand="show$gitCommand" othersCommand "$@";;

    subdo)
	quotedArgs=; [ $# -eq 0 ] || printf -v quotedArgs ' %q' "$@"
	# FIXME: Extract FILE arguments and pass them to the source command.
	readarray -t submodules < <("git-$scope" submodules --no-header 2>/dev/null | sort --unique)
	[ ${#submodules[@]} -gt 0 ] || exit 99
	$EXEC git-subdo --for "${submodules[@]}" \; "$@";;

    inout|io?(files|submodules)|ab)
	if [ -n "$scopeInoutNote" ]; then
	    $EXEC echo "Note: ${gitCommand} ${scopeInoutNote}"
	else
	    $EXEC git-"${scopeCommand[@]}" "${argsForLogScopeCommands[@]}" --with-range ' ' --reverse -2 "$gitCommand" RANGE \; "$@"
	fi
	;;

	(\
l?(h|g|og)?(except)by|\
@(log?(v|files)|commit@(keyword|taskid)tally|turmoil)?(st|i|I|samefiles)?(except)by|\
lc?([fh]|@(st|i|I|samefiles))?(except)by|\
lc?(l)@(g|changed|touched)?(except)by|\
@(@(log?(v)|show)@(last|first)|@(l?(o)g?(v)|count))@(g|changed|touched)?(except)by|\
l?(o)g?([fv]|merges)?(except)by|\
@(l?(o)|count?(f)|countmaxdaycommits|commitsperday|log@(distribution|@(msg|size)stat)|l?(o)gtitleg|brlifetimes|devstat)?(except)by|\
who@(when|first|last)by?(st|i|I|samefiles)|\
activity?(except)by\
)
	[[ "$gitCommand" = lg?(except)by ]] && gitCommand="onelinelog${gitCommand#lg}"
	othersCommand "$@"
	;;

    (\
@(show|tree)[ou]url?(f)|\
co[pr]s?(s)|\
revert?(commit)|\
correct|commit@(identical|like|relate|continue)|amendrelate\
)
	withAggregateCommit "$gitCommand" "$@";;
    (\
@(ad|ov)p|\
createbr|stackbrfrom|reset[mn]|detach|wipe|\
@(cat|cp)?(p)\
)
	withAggregateCommit --single-only "$gitCommand" "$@";;

    revertfiles)
	withAggregateCommit revert --selected "$@";;
    reverthunk)
	withAggregateCommit revert --patch "$@";;
    showfiles)
	withAggregateCommit showfiles "$@";;

    (\
fix@(up|amend|wording)?(rb)|\
check|command|exec|sedreword|rewordaddprefix|rewordremovescope|\
rb|rbcheck|rb?(n)i|segregate@(commits|andbifurcate)|bifurcate|rblastfixup|\
move-to-branch|create-merge|uncommit-to-stash|uncommit-to-@(branch|nextbr|merge)|\
bisecthere\
)
	$EXEC echo "Note: $gitCommand cannot work across branches.";;

    wipe@(g|changed|touched))
	withAggregateCommitWithLastArg "log${gitCommand#wipe}" wipe "$@";;

    base)
	$EXEC git-"${scopeCommand[@]}" --no-range -3 name-rev --name-only RANGE \; --no-git-color "$@";;
    baselg)
	$EXEC git-"${scopeCommand[@]}" --no-range -2 lg1 RANGE \; "$@";;
    bases)
	$EXEC git-"${scopeCommand[@]}" --no-range -2 show RANGE \; "$@";;
    pred)
	$EXEC git-"${scopeCommand[@]}" --no-range --one-more -3 name-rev --name-only RANGE \; --no-git-color "$@";;
    predlg)
	$EXEC git-"${scopeCommand[@]}" --no-range --one-more -2 lg1 RANGE \; "$@";;
    preds)
	$EXEC git-"${scopeCommand[@]}" --no-range --one-more -2 show RANGE \; "$@";;
    bisect)
	subCommand="$1"; shift
	case "$subCommand" in
	    skip)   readarray -t ranges < <(${EXEC#exec} git-"${scopeCommand[@]}" -2 echo RANGE \; --separate-errors --no-header --no-git-color "$@");;
	    *)	    readarray -t ranges < <(${EXEC#exec} git-"${scopeCommand[@]}" --no-range -3 name-rev --name-only RANGE \; --separate-errors --no-header --no-git-color "$@");;
	esac
	[ ${#ranges[@]} -gt 0 ] || exit 99
	$EXEC git bisect "$subCommand" "${ranges[@]}" "$@"
	;;
    bisectthosefiles)
	withAggregateFiles '' bisect start "$@";;

    @(l@([cg]|og|ogv)|l@([cg]|og|ogv|ghi)ofchangesetfiles|whatdid|changesetfiles|churn|who@(when|first|last|created|lasttouched|did?(f)|owns|contributed|what))thosefiles)
	withAggregateFiles '' "${gitCommand%thosefiles}" "$@";;
    lghithosefiles)
	withAggregateFiles '' "${gitCommand%thosefiles}files" "$@";;
    @(who@(g|changed|touched))thosefiles)
	withAggregateFiles --except-last "${gitCommand%thosefiles}" "$@";;
    @(whatdid|churn|who@(when|first|last|created|lasttouched|did?(f)|g|changed|touched|owns|contributed|what))here)
	aggregateWithRangeCommand "${gitCommand%here}" "$@";;
    changesetfileshere@(st|i|I|samefiles)?(mine|others|team))
	$EXEC git-"${scopeCommand[@]}" "${argsForLogScopeCommands[@]}" -2 "changesetfiles${gitCommand#changesetfileshere}" RANGE \; "$@";;
    changesetfileshere@(st|i|I|samefiles)?(except)by)
	gitCommand="changesetfiles${gitCommand#changesetfileshere}" othersCommand "$@";;
    changesetfileshere?(mine|others|team)passedfiles)
	gitCommand="changesetfiles${gitCommand#changesetfileshere}"; gitCommand="${gitCommand%passedfiles}"
	aggregateWithRangeCommand "$gitCommand" "$@";;
    changesetfileshere?(except)bypassedfiles)
	gitCommand="changesetfiles${gitCommand#changesetfileshere}"; gitCommand="${gitCommand%passedfiles}"
	othersCommand "$@";;
    changesetfileshere?(mine|others|team))
	quotedArgs=; [ $# -eq 0 ] || printf -v quotedArgs ' %q' "$@"
	aggregateFilesSuffix="${gitCommand#changesetfileshere}" \
	    withAggregateSelectedFiles "$scope changesetfilesherepassedfiles${quotedArgs}";;
    changesetfileshere?(except)by)
	quotedAuthorsAndRange="$(gitCommand=quoted othersCommand "$@")" || exit $?
	withAggregateSelectedFiles "$scope changesetfilesherepassedfiles${quotedAuthorsAndRange}";;

    emaillog)
	GIT_REVRANGE_SEPARATE_ERRORS=t \
	    $EXEC git-email-command "$scope log --no-header" "$@";;
    emaillc)
	GIT_REVRANGE_SEPARATE_ERRORS=t \
	    $EXEC git-email-command "$scope lc --no-header" "$@";;

    '')	echo >&2 'ERROR: No GIT-COMMAND.'; echo >&2; printUsage "$0" >&2; exit 2;;
    *)	source "${BASH_SOURCE[0]/aggregate-/custom-}" "$gitCommand" \; "$@";;
esac
