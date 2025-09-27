import React from 'react'
import { ConnectButton } from '@mysten/dapp-kit'
import { Wallet, ArrowRight } from 'lucide-react'
import SafeNotifyLogo from './SafeNotifyLogo.tsx'

const WalletConnection: React.FC = () => {
  return (
    <div className="text-center py-16">
      <div className="max-w-md mx-auto">
        <div className="mb-8">
          <SafeNotifyLogo size={80} className="mx-auto mb-4 drop-shadow-lg" animated={true} />
          <h1 className="text-3xl font-bold text-gray-900 mb-2">
            Welcome to SafeNotify
          </h1>
          <p className="text-gray-600">
            Connect your Sui wallet to start monitoring and reporting token safety.
          </p>
        </div>

        <div className="card mb-8">
          <div className="flex items-center justify-center mb-4">
            <Wallet className="h-8 w-8 text-gray-400" />
          </div>
          <h3 className="text-lg font-semibold mb-2">Connect Your Wallet</h3>
          <p className="text-gray-600 text-sm mb-6">
            Connect your Sui wallet to access token monitoring, submit feedback, and view community reports.
          </p>
          <ConnectButton className="w-full" />
        </div>

        <div className="grid grid-cols-1 gap-4 text-left">
          <div className="flex items-start space-x-3">
            <ArrowRight className="h-5 w-5 text-sui-blue mt-0.5 flex-shrink-0" />
            <div>
              <h4 className="font-medium text-gray-900">Real-time Monitoring</h4>
              <p className="text-sm text-gray-600">
                Automatically scan tokens in your wallet for suspicious activity
              </p>
            </div>
          </div>
          
          <div className="flex items-start space-x-3">
            <ArrowRight className="h-5 w-5 text-sui-blue mt-0.5 flex-shrink-0" />
            <div>
              <h4 className="font-medium text-gray-900">Community Feedback</h4>
              <p className="text-sm text-gray-600">
                Submit ratings and reports to help other users stay safe
              </p>
            </div>
          </div>
          
          <div className="flex items-start space-x-3">
            <ArrowRight className="h-5 w-5 text-sui-blue mt-0.5 flex-shrink-0" />
            <div>
              <h4 className="font-medium text-gray-900">AI Risk Analysis</h4>
              <p className="text-sm text-gray-600">
                Get AI-powered risk assessments based on on-chain behavior
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default WalletConnection