# Or use devcontainer CLI to open in VS Code, then run:
cd ~
rm -rf renode_portable
wget https://github.com/renode/renode/releases/download/v1.16.1/renode-1.16.1.linux-arm64-portable-dotnet.tar.gz
tar -xzf renode-1.16.1.linux-arm64-portable-dotnet.tar.gz
rm renode-1.16.1.linux-arm64-portable-dotnet.tar.gz
mv renode_1.16.1-dotnet_portable /opt/renode
ln -s /opt/renode/renode /usr/local/bin/renode

# Then verify:
renode --version