import React from 'react'
import { useCurrentAccount, useDisconnectWallet, ConnectButton } from '@mysten/dapp-kit'
import { Shield, AlertTriangle, CheckCircle, XCircle, Settings } from 'lucide-react'
import SafeNotifyLogo from './components/SafeNotifyLogo.tsx'
import WalletConnection from './components/WalletConnection.tsx'
import TokenMonitor from './components/TokenMonitor.tsx'
import Dashboard from './components/Dashboard.tsx'
import FeedbackInterface from './components/FeedbackInterface.tsx'
import DeploymentGuide from './components/DeploymentGuide.tsx'

function App() {
  const currentAccount = useCurrentAccount()
  const { mutate: disconnect } = useDisconnectWallet()
  const [activeTab, setActiveTab] = React.useState('monitor')

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <header className="bg-white shadow-sm border-b">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between items-center h-16">
            <div className="flex items-center space-x-3">
              <SafeNotifyLogo size={32} className="drop-shadow-lg" />
              <div>
                <h1 className="text-xl font-bold text-gray-900">SafeNotify</h1>
                <p className="text-sm text-gray-600">Sui Token Safety Scanner</p>
              </div>
            </div>
            
            <div className="flex items-center space-x-4">
              {currentAccount ? (
                <div className="flex items-center space-x-3">
                  <div className="text-sm">
                    <p className="text-gray-900 font-medium">Connected</p>
                    <p className="text-gray-600 truncate max-w-[150px]">
                      {currentAccount.address}
                    </p>
                  </div>
                  <button
                    onClick={() => disconnect()}
                    className="btn-secondary text-sm"
                  >
                    Disconnect
                  </button>
                </div>
              ) : (
                <ConnectButton />
              )}
            </div>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {!currentAccount ? (
          <WalletConnection />
        ) : (
          <div className="space-y-8">
            {/* Navigation Tabs */}
            <div className="bg-white rounded-lg shadow-sm p-1">
              <nav className="flex space-x-1">
                {[
                  { id: 'monitor', label: 'Token Monitor', icon: Shield },
                  { id: 'dashboard', label: 'Risk Dashboard', icon: AlertTriangle },
                  { id: 'feedback', label: 'Submit Feedback', icon: CheckCircle },
                  { id: 'deploy', label: 'Deploy Contract', icon: Settings },
                ].map((tab) => {
                  const Icon = tab.icon
                  return (
                    <button
                      key={tab.id}
                      onClick={() => setActiveTab(tab.id)}
                      className={`flex items-center space-x-2 px-4 py-2 rounded-lg text-sm font-medium transition-colors ${
                        activeTab === tab.id
                          ? 'bg-sui-blue text-white'
                          : 'text-gray-600 hover:text-gray-900 hover:bg-gray-100'
                      }`}
                    >
                      <Icon className="h-4 w-4" />
                      <span>{tab.label}</span>
                    </button>
                  )
                })}
              </nav>
            </div>

            {/* Tab Content */}
            {activeTab === 'monitor' && (
              <section>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Your Wallet Tokens</h2>
                <TokenMonitor />
              </section>
            )}

            {activeTab === 'dashboard' && (
              <section>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Risk Dashboard</h2>
                <Dashboard />
              </section>
            )}

            {activeTab === 'feedback' && (
              <section>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Submit Feedback</h2>
                <FeedbackInterface />
              </section>
            )}

            {activeTab === 'deploy' && (
              <section>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Smart Contract Deployment</h2>
                <DeploymentGuide />
              </section>
            )}
          </div>
        )}
      </main>

      {/* Footer */}
      <footer className="bg-white border-t mt-16">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            <div>
              <div className="flex items-center space-x-2 mb-4">
                <SafeNotifyLogo size={24} />
                <span className="font-bold text-gray-900">SafeNotify</span>
              </div>
              <p className="text-gray-600 text-sm">
                Community-driven platform for identifying and reporting scam tokens on the Sui blockchain.
              </p>
            </div>
            
            <div>
              <h3 className="font-semibold text-gray-900 mb-4">Features</h3>
              <ul className="space-y-2 text-sm text-gray-600">
                <li className="flex items-center">
                  <CheckCircle className="h-4 w-4 text-green-500 mr-2" />
                  Real-time Token Monitoring
                </li>
                <li className="flex items-center">
                  <CheckCircle className="h-4 w-4 text-green-500 mr-2" />
                  Community Feedback System
                </li>
                <li className="flex items-center">
                  <CheckCircle className="h-4 w-4 text-green-500 mr-2" />
                  AI Risk Assessment
                </li>
                <li className="flex items-center">
                  <CheckCircle className="h-4 w-4 text-green-500 mr-2" />
                  Reputation Management
                </li>
              </ul>
            </div>
            
            <div>
              <h3 className="font-semibold text-gray-900 mb-4">Safety Levels</h3>
              <div className="space-y-2">
                <div className="flex items-center space-x-2">
                  <span className="badge-safe">Safe</span>
                  <span className="text-sm text-gray-600">Low risk, verified token</span>
                </div>
                <div className="flex items-center space-x-2">
                  <span className="badge-warning">Suspicious</span>
                  <span className="text-sm text-gray-600">Medium risk, proceed with caution</span>
                </div>
                <div className="flex items-center space-x-2">
                  <span className="badge-danger">Scam</span>
                  <span className="text-sm text-gray-600">High risk, avoid interaction</span>
                </div>
              </div>
            </div>
          </div>
          
          <div className="border-t mt-8 pt-8 text-center text-sm text-gray-600">
            <p>&copy; 2024 SafeNotify. Built for the Sui ecosystem.</p>
          </div>
        </div>
      </footer>
    </div>
  )
}

export default App