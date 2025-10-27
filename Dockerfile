# 1. Start with an official Python base image
FROM python:3.10-slim

# 2. Set environment variables
# Prevents Python from writing .pyc files
ENV PYTHONDONTWRITEBYTECODE 1
# Ensures Python output is sent straight to the terminal
ENV PYTHONUNBUFFERED 1

# 3. Create a directory for the app code
WORKDIR /app

# 4. Install system dependencies (for psycopg2)
# We install -dev packages to build psycopg2, then remove them
RUN apt-get update \
  && apt-get install -y --no-install-recommends gcc libpq-dev \
  && pip install --upgrade pip \
  && rm -rf /var/lib/apt/lists/*

# 5. Install Python dependencies
# First, copy just the requirements file to cache this step
COPY requirements.txt .
RUN pip install -r requirements.txt

# 6. Copy the rest of your application code into the image
COPY . .

# 7. Expose the port the app runs on
EXPOSE 8000

# 8. The command to run when the container starts
# We use Gunicorn, a production-ready web server
# We'll install it first
RUN pip install gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "django_app.wsgi:application"]