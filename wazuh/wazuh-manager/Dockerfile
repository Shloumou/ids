FROM wazuh/wazuh:latest

COPY ossec.conf /var/ossec/etc/ossec.conf

RUN /var/ossec/bin/wazuh-control enable

EXPOSE 55000 1514 1515

CMD ["/var/ossec/bin/wazuh-control", "start"]