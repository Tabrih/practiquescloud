Host bastion
    HostName ${bastion_ip}
    User ec2-user
    IdentityFile ~/.ssh/bastion.pem
    StrictHostKeyChecking no

${private_hosts}
