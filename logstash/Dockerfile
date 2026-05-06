FROM docker.elastic.co/logstash/logstash:7.10.0

COPY logstash.conf /usr/share/logstash/pipeline/logstash.conf
COPY pipelines.yml /usr/share/logstash/pipeline/pipelines.yml

RUN bin/logstash-plugin install logstash-input-beats
RUN bin/logstash-plugin install logstash-output-elasticsearch

CMD ["logstash", "-f", "/usr/share/logstash/pipeline/logstash.conf"]