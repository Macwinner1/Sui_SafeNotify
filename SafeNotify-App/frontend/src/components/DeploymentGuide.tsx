import React, { useState } from 'react'
import { safeNotifyContract } from '../contract'
import { Copy, ExternalLink, CheckCircle, AlertTriangle, Terminal, FileText } from 'lucide-react'
import SafeNotifyLogo from './SafeNotifyLogo.tsx'

const DeploymentGuide: React.FC = () => {
  const [copied, setCopied] = useState<string | null>(null)
  const isDeployed = safeNotifyContract.isDeployed()

  const copyToClipboard = (text: string, type: string) => {
    navigator.clipboard.writeText(text)
    setCopied(type)
    setTimeout(() => setCopied(null), 2000)
  }

  const deploymentSteps = [
    {
      title: "1. Set Up Sui CLI",
      description: "Configure Sui CLI for testnet deployment",
      commands: [
        "sui client",
        "sui client new-env --alias testnet --rpc https://fullnode.testnet.sui.io:443",
        "sui client switch --env testnet"
      ]
    },
    {
      title: "2. Get Testnet SUI",
      description: "Fund your wallet with testnet SUI for gas fees",
      commands: [
        "sui client faucet"
      ]
    },
    {
      title: "3. Deploy Smart Contract",
      description: "Build and publish the SafeNotify contract",
      commands: [
        "cd contracts",
        "sui move build",
        "sui client publish --gas-budget 100000000"
      ]
    },
    {
      title: "4. Update Frontend Config",
      description: "Configure the frontend with your deployed package ID",
      isCode: true,
      code: `{
  "packageId": "YOUR_PACKAGE_ID_HERE",
  "network": "testnet",
  "moduleNames": {
    "safeNotify": "safe_notify"
  }
}`
    }
  ]

  return (
    <div className="space-y-6">
      {/* Status Header */}
      <div className={`p-6 rounded-lg border-2 ${
        isDeployed 
          ? 'bg-green-50 border-green-200' 
          : 'bg-yellow-50 border-yellow-200'
      }`}>
        <div className="flex items-center space-x-3 mb-4">
          {isDeployed ? (
            <SafeNotifyLogo size={32} className="drop-shadow-lg" />
          ) : (
            <SafeNotifyLogo size={32} className="drop-shadow-lg opacity-70" />
          )}
          <div>
            <h2 className={`text-xl font-bold ${
              isDeployed ? 'text-green-800' : 'text-yellow-800'
            }`}>
              {isDeployed ? 'Contract Deployed!' : 'Contract Not Deployed'}
            </h2>
            <p className={`text-sm ${
              isDeployed ? 'text-green-600' : 'text-yellow-600'
            }`}>
              {isDeployed 
                ? 'Your SafeNotify contract is live on Sui testnet'
                : 'Deploy the smart contract to enable full functionality'
              }
            </p>
          </div>
        </div>
        
        {isDeployed && (
          <div className="bg-white rounded-lg p-4 border">
            <h3 className="font-medium text-gray-900 mb-2">Deployment Info</h3>
            <div className="flex items-center justify-between">
              <span className="text-sm text-gray-600">Package ID:</span>
              <div className="flex items-center space-x-2">
                <code className="bg-gray-100 px-2 py-1 rounded text-xs font-mono">
                  {safeNotifyContract.getPackageId()}
                </code>
                <button
                  onClick={() => copyToClipboard(safeNotifyContract.getPackageId(), 'packageId')}
                  className="text-gray-400 hover:text-gray-600"
                >
                  {copied === 'packageId' ? <CheckCircle className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Deployment Instructions */}
      {!isDeployed && (
        <div className="card">
          <h3 className="text-lg font-medium text-gray-900 mb-4">
            Deploy SafeNotify Smart Contract
          </h3>
          
          <div className="space-y-6">
            {deploymentSteps.map((step, index) => (
              <div key={index} className="border-l-4 border-sui-blue pl-4">
                <h4 className="font-medium text-gray-900 mb-2">{step.title}</h4>
                <p className="text-sm text-gray-600 mb-3">{step.description}</p>
                
                {step.isCode ? (
                  <div className="bg-gray-900 rounded-lg p-4 relative">
                    <div className="flex items-center justify-between mb-2">
                      <span className="text-gray-400 text-xs">frontend/src/contract-config.json</span>
                      <button
                        onClick={() => copyToClipboard(step.code!, 'config')}
                        className="text-gray-400 hover:text-gray-200"
                      >
                        {copied === 'config' ? <CheckCircle className="h-4 w-4" /> : <Copy className="h-4 w-4" />}
                      </button>
                    </div>
                    <pre className="text-green-400 text-sm overflow-x-auto">
                      {step.code}
                    </pre>
                  </div>
                ) : (
                  <div className="space-y-2">
                    {step.commands?.map((command, cmdIndex) => (
                      <div key={cmdIndex} className="bg-gray-900 rounded-lg p-3 relative">
                        <div className="flex items-center justify-between">
                          <code className="text-green-400 text-sm font-mono">
                            $ {command}
                          </code>
                          <button
                            onClick={() => copyToClipboard(command, `cmd-${index}-${cmdIndex}`)}
                            className="text-gray-400 hover:text-gray-200 ml-2"
                          >
                            {copied === `cmd-${index}-${cmdIndex}` ? (
                              <CheckCircle className="h-4 w-4" />
                            ) : (
                              <Copy className="h-4 w-4" />
                            )}
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            ))}
          </div>

          <div className="mt-6 p-4 bg-blue-50 rounded-lg">
            <div className="flex items-start space-x-2">
              <FileText className="h-5 w-5 text-blue-600 flex-shrink-0 mt-0.5" />
              <div className="text-sm text-blue-800">
                <p className="font-medium mb-1">Need Help?</p>
                <p className="text-blue-600">
                  Check the{' '}
                  <code className="bg-blue-100 px-1 rounded">DEPLOYMENT_GUIDE.md</code>{' '}
                  file in the project root for detailed instructions and troubleshooting.
                </p>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Current Features */}
      <div className="card">
        <h3 className="text-lg font-medium text-gray-900 mb-4">
          {isDeployed ? 'Available Features' : 'Demo Features (Mock Data)'}
        </h3>
        
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="flex items-start space-x-3">
            <div className={`p-1 rounded ${
              isDeployed ? 'bg-green-100' : 'bg-gray-100'
            }`}>
              <CheckCircle className={`h-4 w-4 ${
                isDeployed ? 'text-green-600' : 'text-gray-500'
              }`} />
            </div>
            <div>
              <h4 className="font-medium text-gray-900">Token Monitoring</h4>
              <p className="text-sm text-gray-600">
                Scan wallet tokens and display risk scores
              </p>
            </div>
          </div>
          
          <div className="flex items-start space-x-3">
            <div className={`p-1 rounded ${
              isDeployed ? 'bg-green-100' : 'bg-gray-100'
            }`}>
              <CheckCircle className={`h-4 w-4 ${
                isDeployed ? 'text-green-600' : 'text-gray-500'
              }`} />
            </div>
            <div>
              <h4 className="font-medium text-gray-900">Community Feedback</h4>
              <p className="text-sm text-gray-600">
                Submit and vote on token safety reports
              </p>
            </div>
          </div>
          
          <div className="flex items-start space-x-3">
            <div className={`p-1 rounded ${
              isDeployed ? 'bg-green-100' : 'bg-gray-100'
            }`}>
              <CheckCircle className={`h-4 w-4 ${
                isDeployed ? 'text-green-600' : 'text-gray-500'
              }`} />
            </div>
            <div>
              <h4 className="font-medium text-gray-900">Risk Dashboard</h4>
              <p className="text-sm text-gray-600">
                View system-wide safety statistics
              </p>
            </div>
          </div>
          
          <div className="flex items-start space-x-3">
            <div className={`p-1 rounded ${
              isDeployed ? 'bg-green-100' : 'bg-gray-100'
            }`}>
              <CheckCircle className={`h-4 w-4 ${
                isDeployed ? 'text-green-600' : 'text-gray-500'
              }`} />
            </div>
            <div>
              <h4 className="font-medium text-gray-900">User Reputation</h4>
              <p className="text-sm text-gray-600">
                Track community contribution quality
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default DeploymentGuide