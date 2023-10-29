#!/bin/bash

# Расчет md5 контрольных сумм для файлов папки

find -type f -exec md5sum "{}" + > checklist.chk