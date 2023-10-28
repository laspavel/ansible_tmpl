#!/usr/bin/env python3.6

# Синхронизация данных CMDB and Zabbix

import logging
from datetime import datetime, date, time
import sys
import json
import re
import os
import ipaddress
from configparser import ConfigParser
import pymssql
import ipcalc
import warnings
import time


def check_ip(ip):
    try:
        ipaddress.ip_address(ip)
    except ValueError:
        return False
    else:
        return True

try:
    # Читаем конфигурацию
    config = ConfigParser()
    config.read('config.ini')

    logging.basicConfig(format='%(asctime)s - %(filename)s - %(levelname)s: %(message)s',datefmt='%d.%m.%Y %H:%M:%S', filename=config.get('log', 'file'), level=logging.INFO)
    logging.getLogger().addHandler(logging.StreamHandler())
    warnings.filterwarnings('ignore', message='Unverified HTTPS request')

    # Старт
    logging.info("Starting ... ")
    print('1111111')
    # Подлючаемся к стейкхолдерам (MSSQL)
    conn = pymssql.connect(config.get('db', 'server'), config.get('db', 'user'), config.get('db', 'password'), config.get('db', 'dbname'))
    print('2222222')
    cursor = conn.cursor(as_dict=True)
    print('3333333')
    cursor.execute('SELECT @@VERSION as version')
    print('4444444')
    logging.info('Connected to %s' % cursor.fetchone()['version'])

    # Начальные данные
#    cursor.execute(
#        'SELECT sysc.id as sysc_id, sysc.name as sysc_name, sysc.atbid as '
#        'sysc_atbid, sysc.sysplatformid as sysc_sysplatformid,
    #        sysp.platformname as sysp_platformname, sysc.scopeid as sysc_scopeid,sco.scopename as sco_scopename, sysc.sysstateid as sysc_sysstateid, sta.name as sta_name, sysc.primaryip as sysc_primaryip, sysc.comment as sysc_comment,sysc.supportteamid as sysc_supportteamid,sup.name as sup_name, sysi.domain as sysi_domain, sysc.systypeid as sysc_systypeid,syst.name as syst_name FROM [dbo].[syscatalog] sysc LEFT JOIN [dbo].[sysplatform] sysp ON sysc.sysplatformid=sysp.id LEFT JOIN [dbo].[scope] sco ON sysc.scopeid=sco.id LEFT JOIN [dbo].[state] sta ON sysc.sysstateid=sta.id LEFT JOIN  [dbo].[supportteam] sup ON sysc.supportteamid=sup.id LEFT JOIN [dbo].[sysinfo] sysi ON sysi.syscatalogid=sysc.id LEFT JOIN [dbo].[systype] syst ON syst.id=sysc.systypeid WHERE sysc.sysstateid!=4 AND sysc.systypeid=5')

    cursor.execute("SELECT sysc.id as sysc_id, sysc.name as sysc_name,sysc.atbid as sysc_atbid, iscatalog.iscode as isn,iscatalog.name as isname, sysc.sysplatformid as sysc_sysplatformid, sysp.platformname as sysp_platformname, sysc.scopeid as sysc_scopeid, sco.scopename as sco_scopename, sysc.sysstateid as sysc_sysstateid, sta.name as sta_name, sysc.primaryip as sysc_primaryip, sysc.comment as sysc_comment, sysc.supportteamid as sysc_supportteamid,sup.name as sup_name, sysi.domain as sysi_domain, sysc.systypeid as sysc_systypeid,syst.name as syst_name FROM [dbo].[syscatalog] sysc LEFT JOIN [dbo].[sysplatform] sysp ON sysc.sysplatformid=sysp.id LEFT JOIN [dbo].[scope] sco ON sysc.scopeid=sco.id LEFT JOIN [dbo].[state] sta ON sysc.sysstateid=sta.id LEFT JOIN  [dbo].[supportteam] sup ON sysc.supportteamid=sup.id LEFT JOIN [dbo].[sysinfo] sysi ON sysi.syscatalogid=sysc.id LEFT JOIN [dbo].[systype] syst ON syst.id=sysc.systypeid LEFT JOIN [itcv2db].[dbo].[linkis2host] on linkis2host.syscatalogid=sysc.id left join iscatalog on iscatalog.id=linkis2host.iscatalogid WHERE sysc.sysstateid!=4 AND sysc.systypeid=5 and (linkis2host.linkis2hoststateid=1 or linkis2host.linkis2hoststateid IS NULL)")

    syscatalogs = cursor.fetchall()

    attrGroups_info = list(set(config.get('groups', 'loadToZabbix').split(',')))

    # Список активных сетей
    cursor.execute(
        'SELECT netb.name as netb_name, netb.id as netb_id, netp.id as netp_id, netp.name as netp_name, netb.netaddress as netb_netaddress, netb.netaddressmask as netb_netaddressmask  FROM [dbo].[netblock] netb LEFT JOIN [dbo].[netplanblock] netp ON netb.netplanblockid=netp.id WHERE netb.statusid!=4 AND netp.statusid!=4')
    rows = cursor.fetchall()

    i = 0
    cmdbhosts = []
    for syscatalog in syscatalogs:
        host = dict();
        host['id'] = syscatalog['sysc_id']
        host['name'] = syscatalog['sysc_name']
        host['atbid'] = syscatalog['sysc_atbid']
        host['sysplatformid'] = syscatalog['sysc_sysplatformid']
        host['sysplatformname'] = syscatalog['sysp_platformname']
        host['scopeid'] = syscatalog['sysc_scopeid']
        host['scopename'] = syscatalog['sco_scopename']
        host['isn']=syscatalog['isn']
        host['isname']=syscatalog['isname']
        host['sysstateid'] = syscatalog['sysc_sysstateid']
        host['sysstatename'] = syscatalog['sta_name']
        host['primaryip'] = syscatalog['sysc_primaryip']
        host['subnet'] = "Неизвестная подсеть"
        host['subnetname'] = None
        host['netaddress'] = None
        host['netblockid'] = 0;
        host['netplanblock'] = "Неизвестное расположение";
        host['netplanblockid'] = 0;
        host['attributes'] = []

        cursor.execute("SELECT sc.atbid as atbid,lc2t.name as attribute_name,"
                       "lc2t.id as attribute_id, llv.valuename as value_name,"
                       "'L'+LTRIM(STR(llv.id)) as value_id FROM [itcv2db].[dbo].[dynamiclistcatalog] dlc join linklistvalue llv on dlc.linklistvalueid=llv.id join syscatalog sc on sc.id=dlc.param1 join linkcatalog2type lc2t on dlc.linkcatalog2typeid=lc2t.id where sc.atbid='"+host['atbid']+"' union Select sc.atbid as atbid, lc2t.name as attribute_name,  lc2t.id as attribute_id, dsc.value as value_name, 'D'+LTRIM(STR(dsc.id)) as value_id FROM [itcv2db].[dbo].[dynamicsimplecatalog] dsc join syscatalog sc on sc.id=dsc.objectid join linkcatalog2type lc2t on dsc.linkcatalog2typeid=lc2t.id where sc.atbid='"+host['atbid']+"'")
        host_attributes_info = cursor.fetchall()

        for host_attribute_info in host_attributes_info:
            host['attributes'].append({'name':{'data':host_attribute_info['attribute_name'],'id':host_attribute_info['attribute_id']},'value':{'data':host_attribute_info['value_name'],'id':host_attribute_info['value_id']}})

        if check_ip(host['primaryip']):
            for row in rows:
                networklink=row['netb_netaddress']+'/'+row['netb_netaddressmask']
                if host['primaryip'] in ipcalc.Network(networklink):
                    host['subnet'] = row['netb_name'] + " [" + row['netb_netaddress'] + "/" + row['netb_netaddressmask'] + "]";
                    host['subnetname'] = row['netb_name'];
                    host['netaddress'] = row['netb_netaddress'];
                    host['netblockid'] = row['netb_id'];
                    host['netplanblock'] = row['netp_name'];
                    host['netplanblockid'] = row['netp_id'];
                    break;

        host['comment'] = syscatalog['sysc_comment'];
        host['supportteamid'] = syscatalog['sysc_supportteamid'];
        host['supportteamname'] = syscatalog['sup_name'];
        host['domain'] = str(syscatalog['sysi_domain'])
        host['systypeid'] = syscatalog['sysc_systypeid'];
        host['osinfoparam3'] = syscatalog['syst_name'];

        cmdbhosts.append(host)
        i += 1

        logging.info("Загружен " + str(i) + " хост из базы CMDB [" + host['atbid'] + "]")

    data={}
    data_desc={}
    for cmdbhost in cmdbhosts:
        host_data={'host':cmdbhost['name'],'ip': cmdbhost['primaryip']}

        if "TI" + str(cmdbhost['systypeid']) not in data:
            data["TI" + str(cmdbhost['systypeid'])]=[]
        data["TI" + str(cmdbhost['systypeid'])].append(host_data)
        data_desc["TI" + str(cmdbhost['systypeid'])]= "Тип ОС: " + cmdbhost['osinfoparam3']

        if "ISP" + str(cmdbhost['scopeid']) not in data:
            data["ISP" + str(cmdbhost['scopeid'])]=[]
        data["ISP" + str(cmdbhost['scopeid'])].append(host_data)
        data_desc["ISP" + str(cmdbhost['scopeid'])]= "Использование: " + cmdbhost['scopename']

        if "SOP" + str(cmdbhost['supportteamid']) not in data:
            data["SOP" + str(cmdbhost['supportteamid'])]=[]
        data["SOP" + str(cmdbhost['supportteamid'])].append(host_data)
        data_desc["SOP" + str(cmdbhost['supportteamid'])]="Сопровождение: " + cmdbhost['supportteamname']

        if "PL" + str(cmdbhost['sysplatformid']) not in data:
            data["PL" + str(cmdbhost['sysplatformid'])]=[]
        data["PL" + str(cmdbhost['sysplatformid'])].append(host_data)
        data_desc["PL" + str(cmdbhost['sysplatformid'])]="Платформа: " + cmdbhost['sysplatformname']

        if "RA" + str(cmdbhost['netplanblockid']) not in data:
            data["RA" + str(cmdbhost['netplanblockid'])]=[]
        data["RA" + str(cmdbhost['netplanblockid'])].append(host_data)
        data_desc["RA" + str(cmdbhost['netplanblockid'])]="Расположение: " + \
                                                      cmdbhost['netplanblock']

        if bool(cmdbhost['isn']) == True:
            if "IS" + str(cmdbhost['isn']) not in data:
                data["IS" + str(cmdbhost['isn'])]=[]
            data["IS" + str(cmdbhost['isn'])].append(host_data)
            data_desc["IS" + str(cmdbhost['isn'])]=cmdbhost['isname']

        if "PO" + str(cmdbhost['netblockid']) not in data:
            data["PO" + str(cmdbhost['netblockid'])]=[]
        data["PO" + str(cmdbhost['netblockid'])].append(host_data)
        data_desc["PO" + str(cmdbhost['netblockid'])]="Подсеть " + cmdbhost[
            'netplanblock'] + ": " + cmdbhost['subnet'].split('[')[0]

    logging.info('Сформировано групп: '+str(len(data_desc)))

    with open('inventory.ini', "w") as lf:
        for dgroups in data:
            lf.write("["+dgroups+"]" + "\n")
            lf.write("# " + data_desc[dgroups] + " " + "\n")
            for group in data[dgroups]:
                lf.write(group['host']+" ansible_host="+group['ip']+" "
                                                                     "ip="+group['ip'] +" ansible_user=root ansible_ssh_extra_args='-o StrictHostKeyChecking=no'" + "\n")
            lf.write("\n")

    logging.info('inventory.ini ОНОВЛЕН !!!')

except Exception as inst:
    logging.error(inst, exc_info=True)

finally:
    logging.info("The end. Bye.")
    exit(0)