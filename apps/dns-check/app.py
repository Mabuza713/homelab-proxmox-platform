import os
import sys
from signal import SIGTERM, signal
from time import sleep

import dns.resolver
from dns.exception import DNSException
from prometheus_client import Gauge, start_http_server

SERVER = os.environ.get("DNS_SERVER", "10.10.103.156")
NAME = os.environ.get("DNS_NAME", "test.mabuza.internal")

dns_up = Gauge("dns_up", "1 if the DNS server answers")

resolver = dns.resolver.Resolver(configure=False)
resolver.nameservers = [SERVER]


def handle_kill(singal_number, frame):
    sys.exit(0)


def check():
    try:
        resolver.resolve(NAME, "A", lifetime=3)
        dns_up.set(1)
    except DNSException:
        dns_up.set(0)


if __name__ == "__main__":
    server = start_http_server(9154)
    signal(SIGTERM, handle_kill)
    while True:
        check()

        sleep(15)
