param location string = resourceGroup().location
param projectName string = 'portalempresa'

// 1. Definição das Subredes usando uma lista de objetos (Array)
var subnetsConfig = [
  {
    name: 'snet-web'
    addressPrefix: '10.0.1.0/24'
  }
  {
    name: 'snet-api'
    addressPrefix: '10.0.2.0/24'
  }
  {
    name: 'snet-db'
    addressPrefix: '10.0.3.0/24'
  }
]

// 2. Criar um Network Security Group (NSG / Firewall) para cada subrede usando loop
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = [for subnet in subnetsConfig: {
  name: 'nsg-${subnet.name}'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-HTTP-Inbound'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '80'
        }
      }
    ]
  }
}]

// 3. Criar a Rede Virtual (VNET) e acoplar as subredes e os NSGs correspondentes
resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-${projectName}-dev'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    // Loop interno para gerar as subredes e vincular o ID do NSG correto
    subnets: [for (subnet, i) in subnetsConfig: {
      name: subnet.name
      properties: {
        addressPrefix: subnet.addressPrefix
        networkSecurityGroup: {
          id: nsg[i].id // Vincula o NSG criado no loop anterior usando o índice [i]
        }
      }
    }]
  }
}

// Saída para o Administrador verificar no terminal
output vnetId string = vnet.id
