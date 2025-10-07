# ---------- Stage 1 : Build stage ----------
# Use a lightweight Node 18 image to compile the app
FROM node:22-alpine AS builder

# Set the working directory inside the container
WORKDIR /app

# Copy only dependency files first — better caching
COPY package*.json ./

# Install all dependencies (no --production so dev deps are included for build)
RUN npm ci

# Copy the rest of the source code into the image
COPY . .

# Build the Next.js app for production
RUN npm run build
# → creates the optimized `.next` folder


# ---------- Stage 2 : Runtime stage ----------
FROM node:22-alpine AS runner
WORKDIR /app

# Set environment variable for production
ENV NODE_ENV=production

# Copy only the build artifacts and production deps
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/package*.json ./

# Install only production dependencies
RUN npm ci --production

# Expose port 3000 so Kubernetes / Docker can reach it
EXPOSE 3000

# Start the Next.js server
CMD ["npm", "start"]
