{%- from "duo/defaults/map.jinja" import duo_data with context %}
{%- set family = grains['os_family']|lower %}

include:
 - duo.pam

{%- if duo_data.use_repo is defined %}

{%- if duo_data.use_repo | to_bool %}

{%- if family == 'debian' %}
{%- set dist = grains['oscodename'] %}
{%- set os = grains['os'] %}
duosecurity:
  pkgrepo.managed:
    - name: {{ duo_data.repo_uri|format({'os' : os, 'dist' : dist, 'comps' : duo_data.repo_comps}) }}
    - dist: {{ dist }}
    - comps: {{ duo_data.repo_comps }}
    - file: /etc/apt/sources.list.d/duosecurity.list
    - key_url: {{ duo_data.key_uri }}
    - require_in:
      - duo_pam_installed

{%- elif family == 'redhat' %}
duosecurity:
  pkgrepo.managed:
    - humanname: Duo Security Repository
    - baseurl: {{ duo_data.repo_uri }}
    - gpgkey: {{ duo_data.key_uri }}
    - gpgcheck: 1
    - require_in:
      - duo_pam_installed
{%- endif %}

{%- else %}

{%- if grains['os_family']|lower == 'debian' %}
{%- set dist = grains['oscodename'] %}
{%- set os = grains['os'] %}
duosecurity_repo_removal:
  pkgrepo.absent:
    - name: {{ duo_data.repo_uri|format({'os': os, 'dist': dist, 'comps' : duo_data.repo_comps}) }}

{%- elif family == 'redhat' %}
duosecurity_repo_removal:
  pkgrepo.absent:
    - name: duosecurity

{%- endif %}

{%- endif %}

{%- endif %}