Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-24.04"
  config.vm.hostname = "devops-lab"

  # Private IP is convenient for the live demo. Forwarded ports provide a
  # localhost fallback if host-only networking is unavailable.
  config.vm.network "private_network", ip: "192.168.56.10"
  config.vm.network "forwarded_port", guest: 8081, host: 8081, host_ip: "127.0.0.1", auto_correct: true
  config.vm.network "forwarded_port", guest: 8080, host: 8080, host_ip: "127.0.0.1", auto_correct: true

  config.vm.provider "virtualbox" do |vb|
    vb.name = "devops-portfolio-lab"
    vb.memory = 4096
    vb.cpus = 2
  end

  config.vm.provision "shell", path: "provision/install.sh"
end
