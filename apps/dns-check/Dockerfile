FROM python:3.13-slim-bookworm
WORKDIR /app

COPY ./requirements.txt /app/
RUN pip install -r requirements.txt

USER nobody

COPY ./ /app/
CMD ["python3", "app.py"]
