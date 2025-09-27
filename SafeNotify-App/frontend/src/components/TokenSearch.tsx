import React, { useState } from 'react'
import { Search, Shield, AlertTriangle, XCircle, ExternalLink, Plus, TrendingUp } from 'lucide-react'
import { safeNotifyContract, TokenStatus } from '../contract'

interface SearchedToken {
  id: string
  name: string
  symbol: string
  coinType: string
  status: TokenStatus
  isVerified: boolean
  marketCap?: string
  volume24h?: string
  holders?: number
}

const TokenSearch: React.FC = () => {
  const [searchQuery, setSearchQuery] = useState('')
  const [searchResults, setSearchResults] = useState<SearchedToken[]>([])
  const [isSearching, setIsSearching] = useState(false)
  const [selectedToken, setSelectedToken] = useState<SearchedToken | null>(null)
  const [showDetails, setShowDetails] = useState(false)

  // Simulated Sui ecosystem tokens database
  const suiTokensDatabase = [
    {
      id: '0x2::sui::SUI',
      name: 'Sui',
      symbol: 'SUI',
      coinType: '0x2::sui::SUI',
      isVerified: true,
      marketCap: '$2.1B',
      volume24h: '$180M',
      holders: 250000
    },
    {
      id: '0xa99b8952d4f7d947ea77fe0ecdcc9e5fc0bcab2841d6e2a5aa00c3044e5544b5::navx::NAVX',
      name: 'NAVX Token',
      symbol: 'NAVX',
      coinType: '0xa99b8952d4f7d947ea77fe0ecdcc9e5fc0bcab2841d6e2a5aa00c3044e5544b5::navx::NAVX',
      isVerified: true,
      marketCap: '$45M',
      volume24h: '$8.2M',
      holders: 15000
    },
    {
      id: '0x5d4b302506645c37ff133b98c4b50a5ae14841659738d6d733d59d0d217a93bf::coin::COIN',
      name: 'USD Coin',
      symbol: 'USDC',
      coinType: '0x5d4b302506645c37ff133b98c4b50a5ae14841659738d6d733d59d0d217a93bf::coin::COIN',
      isVerified: true,
      marketCap: '$850M',
      volume24h: '$125M',
      holders: 85000
    },
    {
      id: '0x027792d9fed7f9844eb4839566001bb6f6cb4804f66aa2da6fe1ee242d896881::coin::COIN',
      name: 'Wormhole ETH',
      symbol: 'WETH',
      coinType: '0x027792d9fed7f9844eb4839566001bb6f6cb4804f66aa2da6fe1ee242d896881::coin::COIN',
      isVerified: true,
      marketCap: '$420M',
      volume24h: '$65M',
      holders: 45000
    },
    {
      id: '0x1::aptos_coin::AptosCoin',
      name: 'Fake Aptos',
      symbol: 'FAPT',
      coinType: '0x1::aptos_coin::AptosCoin',
      isVerified: false,
      marketCap: '$1.2K',
      volume24h: '$450',
      holders: 12
    },
    {
      id: '0xscam123::fake_sui::FAKE_SUI',
      name: 'Sui Classic',
      symbol: 'SUIC',
      coinType: '0xscam123::fake_sui::FAKE_SUI',
      isVerified: false,
      marketCap: '$850',
      volume24h: '$120',
      holders: 8
    }
  ]

  const searchTokens = async (query: string) => {
    if (!query.trim()) {
      setSearchResults([])
      return
    }

    setIsSearching(true)
    
    // Simulate API delay
    await new Promise(resolve => setTimeout(resolve, 500))
    
    try {
      // Filter tokens based on search query
      const filtered = suiTokensDatabase.filter(token => 
        token.name.toLowerCase().includes(query.toLowerCase()) ||
        token.symbol.toLowerCase().includes(query.toLowerCase()) ||
        token.coinType.toLowerCase().includes(query.toLowerCase())
      )

      // Get status for each token from contract
      const tokensWithStatus = await Promise.all(
        filtered.map(async (token) => {
          const status = await safeNotifyContract.getComprehensiveTokenStatus(
            token.coinType, 
            token.name, 
            token.symbol
          )
          return {
            ...token,
            status
          }
        })
      )

      setSearchResults(tokensWithStatus)
    } catch (error) {
      console.error('Error searching tokens:', error)
      setSearchResults([])
    } finally {
      setIsSearching(false)
    }
  }

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault()
    searchTokens(searchQuery)
  }

  const getStatusBadge = (status: 'safe' | 'suspicious' | 'scam', score: number) => {
    switch (status) {
      case 'safe':
        return (
          <div className="flex items-center space-x-2">
            <span className="badge-safe">
              <Shield className="h-3 w-3 mr-1" />
              Safe
            </span>
            <span className="text-xs text-gray-500">{score}/100</span>
          </div>
        )
      case 'suspicious':
        return (
          <div className="flex items-center space-x-2">
            <span className="badge-warning">
              <AlertTriangle className="h-3 w-3 mr-1" />
              Suspicious
            </span>
            <span className="text-xs text-gray-500">{score}/100</span>
          </div>
        )
      case 'scam':
        return (
          <div className="flex items-center space-x-2">
            <span className="badge-danger">
              <XCircle className="h-3 w-3 mr-1" />
              Scam
            </span>
            <span className="text-xs text-gray-500">{score}/100</span>
          </div>
        )
    }
  }

  const shortenAddress = (address: string) => {
    if (address.length > 20) {
      return `${address.slice(0, 10)}...${address.slice(-8)}`
    }
    return address
  }

  const viewTokenDetails = (token: SearchedToken) => {
    setSelectedToken(token)
    setShowDetails(true)
  }

  return (
    <div className="space-y-6">
      {/* Search Section */}
      <div className="card">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-lg font-medium text-gray-900">
            Sui Token Search
          </h3>
          <div className="text-sm text-gray-500">
            Search any token in the Sui ecosystem
          </div>
        </div>

        <form onSubmit={handleSearch} className="flex space-x-4">
          <div className="flex-1 relative">
            <Search className="h-5 w-5 text-gray-400 absolute left-3 top-1/2 transform -translate-y-1/2" />
            <input
              type="text"
              placeholder="Search by token name, symbol, or contract address..."
              className="w-full pl-10 pr-4 py-3 border border-gray-300 rounded-lg text-sm focus:ring-sui-blue focus:border-sui-blue"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>
          <button
            type="submit"
            disabled={isSearching}
            className="btn-primary px-6"
          >
            {isSearching ? 'Searching...' : 'Search'}
          </button>
        </form>

        {/* Quick Search Suggestions */}
        <div className="mt-4">
          <p className="text-sm text-gray-600 mb-2">Popular tokens:</p>
          <div className="flex flex-wrap gap-2">
            {['SUI', 'USDC', 'NAVX', 'WETH'].map((token) => (
              <button
                key={token}
                onClick={() => {
                  setSearchQuery(token)
                  searchTokens(token)
                }}
                className="px-3 py-1 text-xs bg-gray-100 hover:bg-gray-200 rounded-full text-gray-700 transition-colors"
              >
                {token}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* Search Results */}
      {searchResults.length > 0 && (
        <div className="card">
          <h4 className="text-md font-medium text-gray-900 mb-4">
            Search Results ({searchResults.length} found)
          </h4>
          
          <div className="space-y-3">
            {searchResults.map((token) => (
              <div key={token.id} className="border border-gray-200 rounded-lg p-4 hover:bg-gray-50 transition-colors">
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <div className="flex items-center space-x-3 mb-2">
                      <div className="flex items-center space-x-2">
                        <h5 className="font-medium text-gray-900">
                          {token.name}
                        </h5>
                        <span className="text-sm text-gray-500">
                          ({token.symbol})
                        </span>
                        {token.isVerified && (
                          <span className="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-blue-100 text-blue-800">
                            <Shield className="h-3 w-3 mr-1" />
                            Verified
                          </span>
                        )}
                      </div>
                    </div>
                    
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-3">
                      <div>
                        <p className="text-xs text-gray-500">Market Cap</p>
                        <p className="text-sm font-medium">{token.marketCap}</p>
                      </div>
                      <div>
                        <p className="text-xs text-gray-500">24h Volume</p>
                        <p className="text-sm font-medium">{token.volume24h}</p>
                      </div>
                      <div>
                        <p className="text-xs text-gray-500">Holders</p>
                        <p className="text-sm font-medium">{token.holders?.toLocaleString()}</p>
                      </div>
                      <div>
                        <p className="text-xs text-gray-500">Safety Status</p>
                        {getStatusBadge(token.status.status, token.status.riskScore)}
                      </div>
                    </div>
                    
                    <p className="text-xs text-gray-500">
                      Contract: {shortenAddress(token.coinType)}
                    </p>
                  </div>
                  
                  <div className="flex flex-col space-y-2 ml-4">
                    <button
                      onClick={() => viewTokenDetails(token)}
                      className="btn-secondary text-sm flex items-center space-x-1"
                    >
                      <TrendingUp className="h-4 w-4" />
                      <span>View Analysis</span>
                    </button>
                    <button className="btn-primary text-sm flex items-center space-x-1">
                      <Plus className="h-4 w-4" />
                      <span>Add to Watch</span>
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Token Details Modal */}
      {showDetails && selectedToken && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white rounded-lg max-w-2xl w-full max-h-96 overflow-y-auto">
            <div className="p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-medium">
                  {selectedToken.name} ({selectedToken.symbol}) Analysis
                </h3>
                <button
                  onClick={() => setShowDetails(false)}
                  className="text-gray-400 hover:text-gray-600"
                >
                  <XCircle className="h-6 w-6" />
                </button>
              </div>
              
              <div className="space-y-4">
                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <p className="text-sm font-medium text-gray-500">Safety Status</p>
                    {getStatusBadge(selectedToken.status.status, selectedToken.status.riskScore)}
                  </div>
                  <div>
                    <p className="text-sm font-medium text-gray-500">Community Reports</p>
                    <p className="text-sm">{selectedToken.status.totalFeedback} reports</p>
                  </div>
                </div>
                
                <div>
                  <p className="text-sm font-medium text-gray-500 mb-2">Contract Address</p>
                  <div className="flex items-center space-x-2">
                    <code className="text-xs bg-gray-100 px-2 py-1 rounded">
                      {selectedToken.coinType}
                    </code>
                    <button className="text-sui-blue hover:text-blue-800">
                      <ExternalLink className="h-4 w-4" />
                    </button>
                  </div>
                </div>
                
                <div>
                  <p className="text-sm font-medium text-gray-500 mb-2">Risk Assessment</p>
                  <div className="bg-gray-50 p-3 rounded">
                    <p className="text-sm">
                      {selectedToken.status.status === 'safe' && 
                        "This token appears to be legitimate based on community feedback and verification status."}
                      {selectedToken.status.status === 'suspicious' && 
                        "This token has some concerning factors. Exercise caution and do your own research."}
                      {selectedToken.status.status === 'scam' && 
                        "⚠️ Warning: This token has been flagged as potentially fraudulent by the community."}
                    </p>
                  </div>
                </div>
                
                <div className="flex space-x-3">
                  <button className="btn-primary flex-1">
                    Submit Feedback
                  </button>
                  <button className="btn-secondary flex-1">
                    View on Explorer
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* No Results */}
      {searchQuery && searchResults.length === 0 && !isSearching && (
        <div className="card">
          <div className="text-center py-8">
            <Search className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <h3 className="text-lg font-medium text-gray-900 mb-2">No tokens found</h3>
            <p className="text-gray-600">
              Try searching with a different token name, symbol, or contract address.
            </p>
          </div>
        </div>
      )}
    </div>
  )
}

export default TokenSearch