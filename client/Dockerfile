FROM nginx:stable-alpine

RUN rm -rf /usr/share/nginx/html/*

COPY ./client/build/web /usr/share/nginx/html

EXPOSE 80

CMD [ "nginx", "-g", "daemon off;" ]