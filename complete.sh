#! /bin/sh

while getopts :g:e: OPTION
do
    case $OPTION in
	g)
	    gameId=$OPTARG
	    ;;
	e)
	    case $OPTARG in
		int)
		    host=localhost
		    port=41000
		    ;;
		qa)
		    host=localhost
		    port=4100
		    ;;
		prod)
		    host=$LAPTOP_IP
		    port=4100
		    ;;
		*)
		    echo "invalid environment $OPTARG" 1>&2
		    exit 1
	    esac
	    ;;
	*)
	    echo "invalid option $OPTARG" 1>&2
	    exit 1
    esac
done

if [ -z "$host" -o -z "gameId" ]
then
    echo "missing options" 1>&2
    exit 1
fi

# mark it incomplete before marking comlete
curl -i -H 'Content-Type: application/json-patch+json' -X PATCH http://$host:$port/game/$gameId -d '[{ "op": "replace", "path":"/gameStatus", "value":"Playing" }, { "op": "replace", "path": "/endTimestamp", "value": null }]'

# now mark it complete
curl -i -H 'Content-Type: application/json-patch+json' -X PATCH http://$host:$port/game/$gameId -d '[{ "op": "replace", "path":"/gameStatus", "value":"Complete" }]'
