### Кодирование сертификатов для применения в качестве Secret в K8S: ###
```
cat domino.example.com.crt | base64 --wrap=0 > crt_secret.txt
```
```
cat domino.example.com.key | base64 --wrap=0 > key_secret.txt
```

### Раскодирование сертификатов для применения в качестве Secret в K8S: ###
```
cat crt_secret.txt | base64 --decode > domino.example.com.crt
```
```
cat key_secret.txt | base64 --decode > domino.example.com.key
```
