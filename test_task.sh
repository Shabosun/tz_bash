#!/bin/bash


wget --no-check-certificate https://raw.githubusercontent.com/GreatMedivack/files/master/list.out


CURRENT_DATE=$(date +'%d_%m_%h')


if [ -z $1 ]
then
        SERVER="DEFAULT_SERVER"
else
        SERVER=$1
fi

FILENAME=${SERVER}_${CURRENT_DATE}

awk -F " " '{ if ( $3 == "CrashLoopBackOff" || $3 == "Error") {print $1}}' list.out | sed -r 's/(.+)-[[:alnum:]]{10}-[[:alnum:]]{5}$/\1/' > ${FILENAME}_failed.out
awk -F " " '{ if ( $3 == "Running") {print $1}}' list.out | sed -r 's/(.+)-[[:alnum:]]{10}-[[:alnum:]]{5}$/\1/' > ${FILENAME}_running.out


touch ${FILENAME}_report.out && chmod 644 ${FILENAME}_report.out

echo Количество работающих сервисов: $(grep -c $ ${FILENAME}_running.out) > ${FILENAME}_report.out
echo Количество сервисов с ошибками: $(grep -c $ ${FILENAME}_failed.out) >> ${FILENAME}_report.out
echo Имя системного пользователя: $(whoami) >> ${FILENAME}_report.out
echo Дата: $(date +'%d/%m/%h') >> ${FILENAME}_report.out

tar -cvf ${FILENAME} ${FILENAME}_running.out ${FILENAME}_failed.out ${FILENAME}_report.out

if [ -e archives/${FILENAME} ]
then
        echo "Archive already exists"
else
        mv ${FILENAME} archives/
fi

rm ${FILENAME}_running.out ${FILENAME}_failed.out ${FILENAME}_report.out

tar -tvf archives/${FILENAME} > /dev/null && echo "Archive is ok" || echo "Error! Archive was creating with errors"
