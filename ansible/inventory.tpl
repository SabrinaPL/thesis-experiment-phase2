[web]
${web1_name} ansible_host=${web1_ip}
${web2_name} ansible_host=${web2_ip}

[web:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ProxyCommand="ssh -W %h:%p -q ${ssh_user}@${lb_ip} -o IdentityFile=${private_key} -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"'

[loadbalancer]
${lb_name} ansible_host=${lb_ip} private_ip=${lb_private_ip}

[all:vars]
ansible_user=${ssh_user}
ansible_ssh_private_key_file=${private_key}
ansible_python_interpreter=/usr/bin/python3

web_port=${web_port}
lb_port=${lb_port}

webserver1_private_ip=${web1_ip}
webserver2_private_ip=${web2_ip}
