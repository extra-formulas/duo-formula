{%- from "duo/defaults/pam.jinja" import pam_data with context %}

{%- if pam_data.use is defined %}

{%- if pam_data.use | to_bool %}

{%- set pkgs = [ '%s'|format(pam_data.package_name)] %}
{%- do pkgs.extend(pam_data.pkg_deps) %}
duo_pam_installed:
  pkg.installed:
    - pkgs: {{ pkgs|yaml }}

{{ pam_data.config_dir }}:
  file.directory:
    - user: root
    - group: root
    - mode: 755

{{ pam_data.config_dir }}/pam_duo.conf:
  file.managed:
    - source: salt://duo/files/duo.conf
    - template: jinja
    - context:
        ikey: {{ pam_data.config_ikey }}
        skey: {{ pam_data.config_skey }}
        host: {{ pam_data.config_host }}
        optionals: {{ pam_data.config_optionals|json }}
    - user: root
    - group: root
    - mode: 0600
    - force: true
    - replace: true
    - require:
        - pkg: duo_pam_installed
        - file: {{ pam_data.config_dir }}

{%- if pam_data.pam_sshd is defined %}
enable_duo_sshd:
  file.replace:
    - name: {{ pam_data.pam_sshd }}
    - pattern: {{ pam_data.regex_patterns['pattern']|yaml }}
    - flags: ['MULTILINE']
    - repl: {{ pam_data.regex_patterns['repl']|yaml }}
    - append_if_not_found: false
    - require:
        - file: {{ pam_data.config_dir }}/pam_duo.conf
{%- endif %}

{%- else %}

# Uninstallation is not implemented yet :-(

{%- endif %}

{%- endif %}