
{% from "./defaults/authproxy.jinja" import authproxy_data with context -%}

{% if (authproxy_data is defined) and (authproxy_data.use is defined) -%}

{% if authproxy_data.use | to_bool -%}

{{ authproxy_data.package_name }}:
  pkg.installed:
  {% if authproxy_data.authproxy_package_url is defined %}
    - sources:
      - {{ authproxy_data.package_name }}: {{ authproxy_data.authproxy_package_url }}
  {% endif %}
    - required_in:
      - file: {{ authproxy_data.base_directory }}/conf/authproxy.cfg
    - watch_in:
      - service: {{ authproxy_data.service_name }}

{{ authproxy_data.base_directory }}/conf/authproxy.cfg:
  file.managed:
    - source: salt://duo/files/authproxy.cfg.jinja
    - template: jinja
    - context: 
        context: {{ authproxy_data }}
    - user: root
    - group: root
    - mode: 640
    - require_in:
      - service: {{ authproxy_data.service_name }}
    - watch_in:
      - service: {{ authproxy_data.service_name }}

authproxy_running:  
  service.running:
    - name: {{ authproxy_data.service_name }}
    - enable: True

{%- else -%}

duoauthproxy_stopped:  
  service.dead:
    - name: {{ authproxy_data.service_name }}
    - enable: False

duoauthproxy_removal:
  pkg.removed:
    - name: {{ authproxy_data.package_name }}
    - require:
      - service: {{ authproxy_data.service_name }}

{%- endif %}

{%- endif %}