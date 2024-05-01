#!/usr/bin/env python3

import os
import pymssql
import ipaddress
import yaml
from time import sleep
from datetime import datetime
import traceback
import logging
import os
from dotenv import load_dotenv
import yaml
import hashlib
from datetime import datetime, date, time
from time import sleep
import sys
import json
import re
import os
import ipaddress
from pyzabbix import ZabbixAPI, ZabbixAPIException
import ipcalc
import warnings
import requests
import traceback
import time
import socket

stat_err=0
pid_ver=1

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
            logging.fatal('ERR001 - НЕ МОГУ ПОДКЛЮЧИТЬСЯ К CMDB API. Код ошибки: '+str(expt.response.status_code)+'. Ответ: '+str(rapi.text))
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
            logging.fatal('ERR002 - ЗАПРОС К CMDB API ЗАВЕРШИЛСЯ С ОШИБКОЙ. Код ошибки: '+str(expt.response.status_code)+'. Ответ: '+str(rapi.text))
            os.unlink(pidfile)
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
   
def check_ip(ip):
    try:
        ipaddress.ip_address(ip)
    except ValueError:
        return False
    else:
        return True
    
def check_pid(pid):
    try:
        os.kill(pid, 0)
    except OSError:
        return False
    else:
        return True    
    
def get_by_key(iterable, key, value):
    res=[]
    for index, dict_ in enumerate(iterable):
        if key in dict_ and value in dict_[key]:
           res.append(dict_) 
    return res   
   
   
try:
   with open('config.yaml', 'r') as file:
      config = yaml.safe_load(file)
   
   cmdb=CMDBAPI(config['cmdbapi']['host'],config['cmdbapi']['login'],config['cmdbapi']['pass'],config['cmdbapi']['timeout'])
   syscatalogs=cmdb.get.host()
   
   isp_info={}
   ispnames_ = cmdb.get.hostscope()
   for x in ispnames_:
      isp_info[x['id']]={'name':x['name']}
   ispnames=list(map(lambda x: '[ISP'+ str(x['id'])+'] '+x['name'],ispnames_))

   i = 0
   cmdbhosts = []
   for syscatalog in syscatalogs:
      if syscatalog['stateId']!=4 and syscatalog['typeId']==5 and (syscatalog['code'][0:2] != "BT" and syscatalog['code'][0:2] != "AG"):
         host = dict();
         host_data=cmdb.api_request(api_method="host/"+str(syscatalog['code']))
         host['id'] = syscatalog['id']
         host['name'] = syscatalog['name']
         host['atbid'] = syscatalog['code']
         host['primaryip'] = syscatalog['primaryAddress']
         
         cmdbhosts.append(host)
         i += 1
         print(i)

   with open('/tmp/updateos_report2/inventory.ini', "w") as lf:
      lf.write("[AllLinuxHosts]" + "\n")
      for cmdbhost in cmdbhosts:
         lf.write(cmdbhost['name'].lower()+" ansible_host="+cmdbhost['primaryip']+" ip="+cmdbhost['primaryip'] +" ansible_user=root ansible_ssh_extra_args='-o StrictHostKeyChecking=no'\n")

except Exception as e:
   print(datetime.now().strftime("%d-%m-%Y %H:%M:%S") + ': '+str(e)+ '\n'+traceback.format_exc())
finally:
   exit(0)



