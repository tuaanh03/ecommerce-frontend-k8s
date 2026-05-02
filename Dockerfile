## -- Stage 1: Build Angular app --
FROM node:18.18-alpine as build

WORKDIR /app

# Copy package files trước để tận dụng Docker cache cho node_modules
COPY package*.json ./
RUN npm install --force

# Copy toàn bộ source code (Đảm bảo đã sửa URL API thành /api trong code)
COPY . .
RUN npm run build

## -- Stage 2: Run with Nginx + Reverse Proxy --
FROM nginx:alpine

WORKDIR /app

# Tạo non-root user cho nginx (nginx user đã tồn tại trong nginx:alpine)
# RUN addgroup -g 1000 appgroup && \
#     adduser -D -u 1000 -G appgroup appuser

# Copy kết quả build Angular từ stage trước
COPY --from=build /app/dist/angular-ecommerce /usr/share/nginx/html

# Copy nginx config với reverse proxy cho backend nội bộ
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Đảm bảo nginx user có quyền đọc files
RUN chown -R nginx:nginx /usr/share/nginx/html && \
    chmod -R 755 /usr/share/nginx/html


EXPOSE 80

# Chạy nginx (mặc định nginx:alpine dùng user nginx, không phải root)
CMD ["nginx", "-g", "daemon off;"]