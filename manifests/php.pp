# @summary
#   Install a version of PHP supported by Zabbix on system where the default one is too old
# @param manage_php
#   If set, version of PHP to install on systems where default one is not supported by Zabbix (EL8, and EL9 with Zabbix 8.0 or newer).
#   On EL8 and EL9 it defaults to 8.2 for Zabbix 8.0 or newer.
# @param zabbix_version
#   The Zabbix version, used to pick the default PHP version on EL8 and EL9.
#
class zabbix::php (
  Optional[String] $manage_php     = undef,
  String[1]        $zabbix_version = $zabbix::params::zabbix_version,
) inherits zabbix::params {
  # Zabbix 8.0 needs PHP 8.2 or newer, EL8 and EL9 ship older versions
  $el_default = $facts['os']['release']['major'] in ['8', '9'] and versioncmp($zabbix_version, '8.0') >= 0
  $php_version = $manage_php ? {
    undef   => $el_default ? { true => '8.2', default => undef },
    default => $manage_php,
  }

  if $php_version {
    case $facts['os']['family'] {
      'RedHat': {
        case $facts['os']['release']['major'] {
          '8', '9': {
            package { 'php':
              ensure   => $php_version,
              provider => 'dnfmodule',
            }
          }
          default: {
          }
        }
      }
      default: {
      }
    }
  }
}
