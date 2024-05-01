#!/usr/bin/env python3

import os
import yaml
from time import sleep
from datetime import datetime
import traceback
import json
import requests

import traceback
import operator
import re
import os
import sys
import json
import yaml
import xlsxwriter
import csv
import time
import smtplib
from smtplib import SMTP
import smtplib
from smtplib import SMTP
from email import encoders
from email.mime.text import MIMEText
from email.mime.base import MIMEBase
from email.mime.multipart import MIMEMultipart
from email.utils import formatdate
import urllib3
from xlsxwriter.chartsheet import Chartsheet
from xlsxwriter.worksheet import Worksheet
import openpyxl
import warnings
warnings.filterwarnings('ignore', category=UserWarning, module='openpyxl')

class CMDBAPI(object):
    """Класс взаимодействия с API CMDB.
    
    Примеры вызова:
    #   print(cmdb.api_request(api_type='get',api_method='exampleauth'))
    #   print(cmdb.api_request('get','exampleauth'))
    #   print(cmdb.get.exampleauth())

    """    
    def __init__(self, api_host=None, api_user=None,api_password=None,api_timeout=10):
#        self.api_prefix='/api/v1/cmdb/'
        self.api_prefix='/v1/'
        self.token=False
        self.api_timeout=int(api_timeout)
        self.api_host=api_host
        self.api_user=api_user
        self.api_password=api_password
        login_data={"login": api_user,"password": api_password}
        rapi=requests.post(self.api_host+'/auth/default', data=json.dumps(login_data),headers={'Content-Type': 'application/json'},timeout=self.api_timeout)
        try:
            rapi.raise_for_status()
        except requests.HTTPError as expt:
            print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": ERR001 - НЕ МОГУ ПОДКЛЮЧИТЬСЯ К CMDB API. Код ошибки: "+str(expt.response.status_code)+". Ответ: "+str(rapi.text))
            exit(0)
        result=json.loads(rapi.text)
        self.token=result['token']

    def __getattr__(self, attr):
        return CMDBAPIObject(attr,self)

    def api_request(self, api_type='get', api_method='', **params):
        """Метод для выполнения запроса к API.
        :param api_type: название запроса (put, get, post, etc.)
        :param api_method: название метода из списка функций API
        :param params: параметры соответствующего метода API
        :return: данные в формате JSON
        """
        if api_type=='post':
            rapi = requests.post(self.api_host +self.api_prefix +api_method, verify=False, json=params,headers={'Authorization': 'Bearer '+self.token,'Content-Type': 'application/json'}, timeout=self.api_timeout)
        elif api_type=='put':
            rapi = requests.put(self.api_host +self.api_prefix +api_method, verify=False, json=params,headers={'Authorization': 'Bearer '+self.token,'Content-Type': 'application/json'}, timeout=self.api_timeout)
        elif api_type=='delete':
            rapi = requests.detete(self.api_host +self.api_prefix +api_method, verify=False, json=params,headers={'Authorization': 'Bearer '+self.token,'Content-Type': 'application/json'}, timeout=self.api_timeout)
        else:
            rapi = requests.get(self.api_host +self.api_prefix +api_method, verify=False, params=params,headers={'Authorization': 'Bearer '+self.token,'Content-Type': 'application/json'}, timeout=self.api_timeout)
        try:
            rapi.raise_for_status()
        except requests.HTTPError as expt:
            print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": ERR002 - ЗАПРОС К CMDB API ЗАВЕРШИЛСЯ С ОШИБКОЙ. Код ошибки: "+str(expt.response.status_code)+". Ответ: "+str(rapi.text))
            exit(0)
        result = json.loads(rapi.text)
        return result

class CMDBAPIObject:
    """Динамически вычисляемые объекты CMDB API.

    """
    def __init__(self, name, parent):
        self.name = name
        self.parent = parent

    def __getattr__(self, attr):
        """Динамически создаем методы объекта CMDB API.

        """
        def wrapper(*args, **kw):
            return self.parent.api_request(api_type=self.name, api_method='{}'.format(str(attr)),**kw)
        return wrapper
   
try:
    with open('config.yaml', 'r') as file:
        config = yaml.safe_load(file)
 
    cmdbhosts_old={}  
    if os.path.isfile(config['report']['file']):
        wb_in = openpyxl.load_workbook(config['report']['file'],read_only=True)
        ws_in = wb_in['Repo1']
        row_i=1
        for row in ws_in:
            if row_i >1:
                d={}
                for i in range(0, 9):
                    if row[i].value == None:
                        d[i]=''
                    else:
                        d[i]=row[i].value
                cmdbhosts_old[d[1]]={'name': d[0],'atbid': d[1], 'primaryip':d[2], 'environment':d[3] ,'islist':d[4], 'users':d[5], 'servicetime':d[6],'comment':d[7],'status':d[8]}
            row_i+=1
        wb_in.close()
    
    now_time = datetime.now()
    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Подготовка inventory ...")
    cmdb=CMDBAPI(config['cmdbapi']['host'],config['cmdbapi']['login'],config['cmdbapi']['pass'],config['cmdbapi']['timeout'])
    syscatalogs=cmdb.get.host()

    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Получение списка экземпляров ИС из API CMDB ")
    ex_info={}
    exnames_ = cmdb.get.informsysteminstance()
    for x in exnames_:
        ex_info[x['code']]=x['name']
    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Получено записей ИС -> "+str(len(exnames_)))

    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Получение связей экземпляров ИС и хостов")
    exgroups={}
    for exname in exnames_:
        exns = cmdb.api_request(api_method="informsysteminstance/"+str(exname['code'])+"/hosts")
        for esn in exns:
            if esn['code'] in exgroups:
                exgroups[esn['code']].append(str(exname['code']))
                exgroups[esn['code']]=list(set(exgroups[esn['code']]))
            else:
                exgroups[esn['code']]=[str(exname['code'])]

    # isgroups
    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Получено записей экземпляров ИС и хостов -> "+str(len(exgroups)))

    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": Формирование списка хостов ...")
    cmdbhosts = []
    for syscatalog in syscatalogs:
        if syscatalog['stateId']!=4 and syscatalog['typeId']==5 and (syscatalog['code'][0:2] != "BT" and syscatalog['code'][0:2] != "AG" and syscatalog['primaryAddress'].strip()!='127.0.0.1'):
            if syscatalog['code'] in exgroups:
                for islist in exgroups[syscatalog['code']]:
                    host = dict();
                    host['id']=syscatalog['id']
                    host['name'] = syscatalog['name']
                    host['atbid'] = syscatalog['code']
                    host['primaryip'] = syscatalog['primaryAddress'].strip()
                    host['islist_']=islist
                    if islist in ex_info:
                        host['islist']='['+islist+'] '+ex_info[islist]
                    else:
                        host['islist']=islist
                    if islist in config['report']['responds']:
                        host['users']=config['report']['responds'][islist]['users']
                        host['servicetime']=config['report']['responds'][islist]['servicetime']
                        host['comment']=config['report']['responds'][islist]['comment']
                    else:
                        host['users']=config['report']['responds']['default']['users']
                        host['servicetime']=config['report']['responds']['default']['servicetime']
                        host['comment']=config['report']['responds']['default']['comment']
            else:
                host = dict();
                host['id']=syscatalog['id']
                host['name'] = syscatalog['name']
                host['atbid'] = syscatalog['code']
                host['primaryip'] = syscatalog['primaryAddress'].strip()
                host['islist_']=''
                host['islist']=''
                host['users']=''
                host['servicetime']=''
                host['comment']=''

            host_data=cmdb.api_request(api_method="host/"+str(syscatalog['code']))                    
            for hsdata in host_data['attributes']:
                if hsdata['name']=='environment':
                    host['environment'] = hsdata['value']
      
            cmdbhosts.append(host)
            
    cmdbhosts = sorted(cmdbhosts, key=lambda x: x['islist'])
 
    workbook = xlsxwriter.Workbook(config['report']['file'])
    worksheet1 = workbook.add_worksheet("Repo1")
    ethead = workbook.add_format({'bold': True,'bg_color': '#c2c2d6', 'align': 'center','border': 1})
    etred = workbook.add_format({'bold': True, 'bg_color': '#ffc7ce', 'font_color': '#9c5700','border': 1})
    etyellow = workbook.add_format({'bold': True, 'bg_color': '#ffeb9c', 'font_color': '#9c5700','border': 1})
    etorange = workbook.add_format({'bold': True, 'bg_color': '#A06D05', 'font_color': '#FFCC66','border': 1})
    etgreen= workbook.add_format({'bold': True, 'bg_color': '#c6efce', 'font_color': '#006100','border': 1})
    etblue = workbook.add_format({'bold': True, 'bg_color': '#33ccff','font_color': '#006100','border': 1})
    etdefault=workbook.add_format({'bold': True, 'border': 1})

    worksheet1.set_column(0, 8, 20)
    worksheet1.set_column(4, 4, 65)
       
    worksheet1.set_header('Отчет по регламентам обновления')
    worksheet1.set_footer('Дата формирования: ' +now_time.strftime('%d-%m-%Y %H:%M:%S'))
    worksheet1.write(0, 0, 'Hostname', ethead)
    worksheet1.write(0, 1, 'ATBID', ethead)
    worksheet1.write(0, 2, 'IP', ethead)
    worksheet1.write(0, 3, 'Environment', ethead)
    worksheet1.write(0, 4, 'ISLIST', ethead)
    worksheet1.write(0, 5, 'Users', ethead)
    worksheet1.write(0, 6, 'ServiceTime', ethead)
    worksheet1.write(0, 7, 'Comment', ethead)

    hosts_data_repo2={}
    arg1=''
    if len(sys.argv) > 1:
        arg1=' '+sys.argv[1]
        with open('/tmp/updateos_report2/report.json', 'r', encoding='utf-8') as rf:
            data_repo = json.load(rf)
        
        hosts_report2=data_repo['plays'][0]['tasks'][0]['hosts'].keys()
        for host in hosts_report2:
            h2=data_repo['plays'][0]['tasks'][0]['hosts'][host]['ansible_facts']['ansible_default_ipv4']['address']
            print(data_repo['plays'][0]['tasks'][0]['hosts'][host]['changed'])
            print(data_repo['plays'][0]['tasks'][1]['hosts'][host]['changed'])
            print(data_repo['plays'][0]['tasks'][2]['hosts'][host]['changed'])
            print(data_repo['plays'][0]['tasks'][3]['hosts'][host]['changed'])
            print(data_repo['plays'][0]['tasks'][4]['hosts'][host]['changed'])
            print(data_repo['plays'][0]['tasks'][5]['hosts'][host]['changed'])
            if str(data_repo['plays'][0]['tasks'][4]['hosts'][host]['changed'])=='False':
                hosts_data_repo2[h2]={'status':'OK','color':etgreen}
            else:
                hosts_data_repo2[h2]={'status':'NotOK','color':etred}

    worksheet1.write(0, 8, 'Status'+arg1, ethead)

    row = 1
    for cmdbhost in cmdbhosts:
        worksheet1.write(row, 0, cmdbhost['name'], etdefault)
        worksheet1.write(row, 1, cmdbhost['atbid'], etdefault)
        worksheet1.write(row, 2, cmdbhost['primaryip'], etdefault)
        worksheet1.write(row, 3, cmdbhost['environment'], etdefault)
        worksheet1.write(row, 4, cmdbhost['islist'], etdefault)
        if cmdbhost['atbid'] not in cmdbhosts_old:
            worksheet1.write(row, 5, cmdbhost['users'], etdefault)
            worksheet1.write(row, 6, cmdbhost['servicetime'], etdefault)
            worksheet1.write(row, 7, cmdbhost['comment'], etdefault)
            if cmdbhost['primaryip'] in hosts_data_repo2:
                worksheet1.write(row, 8, hosts_data_repo2[cmdbhost['primaryip']]['status'],hosts_data_repo2[cmdbhost['primaryip']]['color'] )
            else:
                worksheet1.write(row, 8, 'Unknown',etdefault )
        else:
            worksheet1.write(row, 5, cmdbhosts_old[cmdbhost['atbid']]['users'], etdefault)
            worksheet1.write(row, 6, cmdbhosts_old[cmdbhost['atbid']]['servicetime'], etdefault)
            worksheet1.write(row, 7, cmdbhosts_old[cmdbhost['atbid']]['comment'], etdefault)
            if cmdbhost['primaryip'] in hosts_data_repo2:
                worksheet1.write(row, 8, hosts_data_repo2[cmdbhost['primaryip']]['status'],hosts_data_repo2[cmdbhost['primaryip']]['color'] )
            else:
                worksheet1.write(row, 8, cmdbhosts_old[cmdbhost['atbid']]['status'], etdefault)
            
        row+=1
       
    workbook.close()
    
    report_file=config['report']['file']
    send_list = config['mail']['send_list']
    part = MIMEBase('application', 'octet-stream')
    part.set_payload(open(report_file, "rb").read())
    encoders.encode_base64(part)
    part.add_header('Content-Disposition', 'attachment; filename= %s' %
                os.path.basename(report_file))

    msg = MIMEMultipart()
    msg['From'] = config['mail']['from']
    msg['To'] = ', '.join(send_list)
    msg['Subject'] = 'Отчет по ответственным за обновления сформированный на ' +now_time.strftime('%d-%m-%Y %H:%M:%S')
    msg.attach(part)

    smtpObj = smtplib.SMTP(config['mail']['server'],config['mail']['port'])
    smtpObj.login(config['mail']['username'],config['mail']['password'])
    smtpObj.sendmail(config['mail']['from'], send_list, msg.as_string())
    smtpObj.quit()    
    print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ": ALL OK !!! ")
except Exception as e:
    print(str(e)+ '\n'+traceback.format_exc())
finally:
    exit(0)



