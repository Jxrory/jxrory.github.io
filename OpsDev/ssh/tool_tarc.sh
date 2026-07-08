# =====================================
# tar over ssh
# rsync/scp style
# =====================================

tarc() {

    local action="$1"
    local mode="$2"

    shift 2


    case "$action-$mode" in


    # =================================
    # 本地 -> 远程
    # =================================

    push-dir)

        local src="$1"
        local dst="$2"

        if [[ -z "$src" || -z "$dst" ]]; then
            echo "Usage: tarc push dir <local> <user@host:path>"
            return 1
        fi

        ssh "${dst%%:*}" \
        "mkdir -p ${dst#*:}"

        tar czf - "$src" |
        ssh "${dst%%:*}" \
        "tar zxf - -C ${dst#*:}"
        ;;


    push-tar)

        local src="$1"
        local dst="$2"

        if [[ -z "$src" || -z "$dst" ]]; then
            echo "Usage: tarc push tar <local> <user@host:file.tar.gz>"
            return 1
        fi

        tar czf - "$src" |
        ssh "${dst%%:*}" \
        "cat > ${dst#*:}"
        ;;



    # =================================
    # 远程 -> 本地
    # =================================

    pull-dir)

        local src="$1"
        local dst="$2"

        if [[ -z "$src" || -z "$dst" ]]; then
            echo "Usage: tarc pull dir <user@host:path> <local>"
            return 1
        fi

        mkdir -p "$dst"

        ssh "${src%%:*}" \
        "tar czf - -C ${src#*:} ." |
        tar zxf - -C "$dst"
        ;;


    pull-tar)

        local src="$1"
        local dst="$2"

        if [[ -z "$src" || -z "$dst" ]]; then
            echo "Usage: tarc pull tar <user@host:file.tar.gz> <local>"
            return 1
        fi

        mkdir -p "$dst"

        ssh "${src%%:*}" \
        "cat ${src#*:}" |
        tar zxf - -C "$dst"
        ;;


    *)
        cat <<EOF

Usage:

  tarc push dir <local> <user@host:path>
      本地目录 -> 远程展开

  tarc push tar <local> <user@host:file.tar.gz>
      本地目录 -> 远程压缩包


  tarc pull dir <user@host:path> <local>
      远程目录 -> 本地展开

  tarc pull tar <user@host:file.tar.gz> <local>
      远程压缩包 -> 本地展开


Examples:

  tarc push dir ./app root@server:/opt/

  tarc push tar ./data root@server:/backup/data.tar.gz

  tarc pull dir root@server:/opt/app ./restore

  tarc pull tar root@server:/backup/data.tar.gz ./restore

EOF
        ;;

    esac
}