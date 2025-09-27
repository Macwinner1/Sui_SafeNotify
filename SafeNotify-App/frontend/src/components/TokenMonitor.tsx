import React, { useState, useEffect } from 'react'
import { useCurrentAccount, useSuiClient } from '@mysten/dapp-kit'
import { Shield, AlertTriangle, XCircle, RefreshCw, Coins, ExternalLink } from 'lucide-react'
import { CoinStruct } from '@mysten/sui/client'
import { safeNotifyContract, TokenStatus } from '../contract'

interface TokenWithStatus {
  objectId: string
  coinType: string
  balance: string
  tokenStatus: TokenStatus
}

const TokenMonitor: React.FC = () => {
  const currentAccount = useCurrentAccount()
  const suiClient = useSuiClient()
  const [tokens, setTokens] = useState<TokenWithStatus[]>([])
  const [loading, setLoading] = useState(true)
  const [refreshing, setRefreshing] = useState(false)
  const [contractDeployed, setContractDeployed] = useState(false)

  useEffect(() => {
    setContractDeployed(safeNotifyContract.isDeployed())
  }, [])

  const fetchTokens = async () => {
    if (!currentAccount) return

    try {
      setRefreshing(true)
      
      // Get all coins owned by the user
      const coins = await suiClient.getAllCoins({
        owner: currentAccount.address,
      })

      // Process coins and get risk assessment from contract
      const tokenStatuses: TokenWithStatus[] = await Promise.all(
        coins.data.map(async (coin: CoinStruct) => {
          // Get token status from contract (or simulation)
          const tokenStatus = await safeNotifyContract.getTokenStatus(coin.coinType)
          
          return {
            objectId: coin.coinObjectId,
            coinType: coin.coinType,
            balance: coin.balance,
            tokenStatus,
          }
        })
      )

      setTokens(tokenStatuses)
    } catch (error) {
      console.error('Error fetching tokens:', error)
    } finally {
      setLoading(false)
      setRefreshing(false)
    }
  }

  useEffect(() => {
    fetchTokens()
  }, [currentAccount])

  const getStatusBadge = (status: 'safe' | 'suspicious' | 'scam') => {
    switch (status) {
      case 'safe':
        return (
          <span className="badge-safe">
            <Shield className="h-3 w-3 mr-1" />
            Safe
          </span>
        )
      case 'suspicious':
        return (
          <span className="badge-warning">
            <AlertTriangle className="h-3 w-3 mr-1" />
            Suspicious
          </span>
        )
      case 'scam':
        return (
          <span className="badge-danger">
            <XCircle className="h-3 w-3 mr-1" />
            Scam
          </span>
        )
    }
  }

  const formatBalance = (balance: string, coinType: string) => {
    const balanceNum = parseInt(balance) / Math.pow(10, 9) // Assuming 9 decimals for SUI
    return `${balanceNum.toFixed(4)} ${coinType.split('::').pop()}`
  }

  const shortenCoinType = (coinType: string) => {
    const parts = coinType.split('::')
    if (parts.length >= 3) {
      return `${parts[0].slice(0, 6)}...::${parts[2]}`
    }
    return coinType.length > 30 ? `${coinType.slice(0, 30)}...` : coinType
  }

  if (loading) {
    return (
      <div className="card">
        <div className="flex items-center justify-center py-12">
          <RefreshCw className="h-8 w-8 text-gray-400 animate-spin" />
          <span className="ml-3 text-gray-600">Loading your tokens...</span>
        </div>
      </div>
    )
  }

  if (tokens.length === 0) {
    return (
      <div className="card">
        <div className="text-center py-12">
          <Coins className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <h3 className="text-lg font-medium text-gray-900 mb-2">No Tokens Found</h3>
          <p className="text-gray-600">
            No tokens were found in your wallet. Make sure your wallet is connected and has tokens.
          </p>
        </div>
      </div>
    )
  }

  return (
    <div className="space-y-4">
      {/* Contract Status Indicator */}
      {!contractDeployed && (
        <div className="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
          <div className="flex items-center space-x-2">
            <AlertTriangle className="h-5 w-5 text-yellow-600" />
            <div>
              <p className="text-sm font-medium text-yellow-800">
                Demo Mode - Contract Not Deployed
              </p>
              <p className="text-xs text-yellow-600">
                Currently showing simulated data. Deploy the smart contract to see real token analysis.
              </p>
            </div>
          </div>
        </div>
      )}
      
      <div className="flex justify-between items-center">
        <p className="text-gray-600">
          Monitoring {tokens.length} token{tokens.length !== 1 ? 's' : ''} in your wallet
          {contractDeployed && <span className="text-green-600 ml-2">• Live Data</span>}
        </p>
        <button
          onClick={fetchTokens}
          disabled={refreshing}
          className="btn-secondary flex items-center space-x-2"
        >
          <RefreshCw className={`h-4 w-4 ${refreshing ? 'animate-spin' : ''}`} />
          <span>Refresh</span>
        </button>
      </div>

      <div className="grid grid-cols-1 gap-4">
        {tokens.map((token) => (
          <div key={token.objectId} className="card">
            <div className="flex items-start justify-between">
              <div className="flex-1">
                <div className="flex items-center space-x-3 mb-2">
                  {getStatusBadge(token.tokenStatus.status)}
                  <span className="text-sm text-gray-500">
                    Risk Score: {token.tokenStatus.riskScore}/100
                  </span>
                </div>
                
                <h3 className="font-medium text-gray-900 mb-1">
                  {shortenCoinType(token.coinType)}
                </h3>
                
                <p className="text-sm text-gray-600 mb-2">
                  Balance: {formatBalance(token.balance, token.coinType)}
                </p>
                
                <div className="flex items-center space-x-4 text-xs text-gray-500">
                  <span>{token.tokenStatus.totalFeedback} community reports</span>
                  <span>Object ID: {token.objectId.slice(0, 8)}...</span>
                </div>
              </div>
              
              <div className="flex flex-col space-y-2">
                <button className="btn-secondary text-sm">
                  View Details
                </button>
                {token.tokenStatus.status === 'scam' && (
                  <button className="btn-danger text-sm">
                    Report Issue
                  </button>
                )}
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export default TokenMonitor