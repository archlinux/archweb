FROM archlinux:latest

RUN pacman -Syu --noconfirm --needed git python uv wget && pacman -Scc --noconfirm

WORKDIR /app

ENV UV_PROJECT_ENVIRONMENT=/opt/venv
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-install-project

COPY . .

# Fetch the style submodule if it was not initialized in the build context
RUN [ -e archlinux_common_style/django ] || \
    (rm -rf archlinux_common_style && \
     git clone --depth 1 https://gitlab.archlinux.org/archlinux/archlinux-common-style.git archlinux_common_style)

# Keep the database in /data so it can be stored in a volume
RUN cp local_settings.py.example local_settings.py && \
    sed -i -e 's/^DEBUG = False/DEBUG = True/' \
        -e "s|'NAME': 'database.db'|'NAME': '/data/database.db'|" local_settings.py && \
    mkdir /data

EXPOSE 8000

# Only load the fixtures into a new database to keep existing data
CMD ["sh", "-c", "if [ -e /data/database.db ]; then new=0; else new=1; fi && \
    uv run ./manage.py migrate && \
    if [ $new = 1 ]; then uv run ./manage.py loaddata */fixtures/*.json; fi && \
    uv run ./manage.py runserver 0.0.0.0:8000"]
