#!/bin/bash
ver=`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`
log_dir=/var/lib/pgsql/${ver}/data/log/
html_dir=/var/lib/pgsql/pgbadger
day_log_rotate=14
day_report_rotate=28

echo "`date` build report && rotate logs"
log_sorted_by_date=`find $log_dir  -printf '%T+ %p\n' |grep ".csv$" | sort |head -n -1 | awk '{print $2}'`
mkdir -p $html_dir
for line in $log_sorted_by_date; do
  pgbadger $line -o $html_dir/`basename $line | sed s/'.csv'//g`.html
  gzip $line
done

#clean_old_logs
log_sorted_by_date=`find $log_dir  -printf '%T+ %p\n' |grep ".csv.gz$" | sort |head -n -${day_log_rotate} | awk '{print $2}'`
for line in $log_sorted_by_date; do
  rm -f $line
done

#clean_old_reports
rep_sorted_by_date=`find $html_dir  -printf '%T+ %p\n' |grep ".html$" | sort |head -n -${day_report_rotate} | awk '{print $2}'`
for line in $rep_sorted_by_date; do
  rm -f $line
done
echo "`date` complete"
echo ""
