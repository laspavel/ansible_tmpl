Linux:
> rpm -ivh nnt-mono-5.0.1.1-5.x86_64.rpm nnt-changetracker-gen7agent-7.0.0.32-90.noarch.rpm ; /opt/nnt/gen7agent//configure-gen7agent.sh https://192.168.17.75/api agent passWord121 /opt/nnt/agent/bin ; /sbin/service nntgen7agent start

Windows:

> C:\Users\Administrator\Downloads>nnt-changetracker-gen7agent-7.0.0.32-102.exe /UseNewHub=true /HUBURL=https://192.168.1.1/api /HUBUSER=agent /HUBPASSWORD=passWord121 /SP- /VERYSILENT /SUPPRESSMSGBOXES

The parameters listed are used to configure the agents HubDetails.xml file which is what the agents use to communicate with the Change Tracker Hub. Descriptions of the parameters are below:


UseNewHub: When this parameter is used and the value set to true, this tells the agent that it is going to connect to a Change Tracker Generation 7 hub. The true value is set by default.
HUBURL: When this parameter is used, the URL of the Hub Server will be specified. This will be configured using either the HTTP or HTTPS protocol, along with the IP Address or Hostname or the device, always appending with /api.
NamePrefix: When this parameter is used, it will allow you to add an extra string of characters to the beginning of the agents host name. This is how it will be displayed on the Change Tracker Hub. This may need to be used if you are monitoring two devices with the same hostname.
NameSuffix: When this parameter is used, it will allow you to add an extra string of characters to the end of the agents host name. This is how it will be displayed on the Change Tracker Hub. This may need to be used if you are monitoring two devices with the same hostname.
HUBUSER: When this parameter is used, a username of a user which has an “agent” role will be specified. By default this will be “agent” but it can be re-configured on the Change Tracker hub. A username is required in order for the agent to function correctly and authenticate with the Change Tracker hub.
HUBPASSWORD: When this parameter is used, the password of the agent user will be specified. By default this will be “passWord121” but it can be re-configured on the Change Tracker hub. A password is required in order for the agent to function correctly and authenticate with the Change Tracker hub.
VERYSILENT: When this parameter is specified and the agent is deployed, the install will be silent and no user interaction will be required on the endpoint.
SUPPRESSMSGBOXES: When this parameter is specified and the agent is deployed, the install will be silent and no user interaction will be required on the endpoint.