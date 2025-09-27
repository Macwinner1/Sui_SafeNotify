import React, { useState, useEffect } from 'react'
import { BarChart3, TrendingUp, Users, AlertTriangle, Shield, Search, ExternalLink } from 'lucide-react'
import { safeNotifyContract } from '../contract'
import TokenSearch from './TokenSearch'

interface DashboardStats {
  totalTokens: number
  flaggedTokens: number
  communityReports: number
  verifiedUsers: number
}

interface TokenRisk {
  id: string
  name: string
  symbol: string
  riskScore: number
  status: 'safe' | 'suspicious' | 'scam'
  reports: number
  lastUpdated: string
}

const Dashboard: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState('')
  const [selectedFilter, setSelectedFilter] = useState<'all' | 'safe' | 'suspicious' | 'scam'>('all')
  const [contractDeployed, setContractDeployed] = useState(false)
  const [dashboardData, setDashboardData] = useState<any>(null)

  useEffect(() => {
    const isDeployed = safeNotifyContract.isDeployed()
    setContractDeployed(isDeployed)
    
    // Load dashboard data
    const data = safeNotifyContract.getMockDashboardData()
    setDashboardData(data)
  }, [])

  if (!dashboardData) {
    return <div className="text-center py-8">Loading dashboard...</div>
  }

  const { stats, recentTokens } = dashboardData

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
              <AlertTriangle className="h-3 w-3 mr-1" />
              Scam
            </span>
            <span className="text-xs text-gray-500">{score}/100</span>
          </div>
        )
    }
  }

  const filteredTokens = recentTokens.filter((token: any) => {
    const matchesSearch = token.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
                         token.symbol.toLowerCase().includes(searchTerm.toLowerCase())
    const matchesFilter = selectedFilter === 'all' || token.status === selectedFilter
    return matchesSearch && matchesFilter
  })

  return (
    <div className="space-y-6">
      {/* Token Search Section */}
      <TokenSearch />
      {/* Contract Status Indicator */}
      {!contractDeployed && (
        <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-2">
              <Shield className="h-5 w-5 text-blue-600" />
              <div>
                <p className="text-sm font-medium text-blue-800">
                  Demo Dashboard - Contract Not Deployed
                </p>
                <p className="text-xs text-blue-600">
                  Showing simulated data. Deploy the contract to see real community data.
                </p>
              </div>
            </div>
            <div className="text-xs text-blue-600">
              Package ID: {safeNotifyContract.getPackageId()}
            </div>
          </div>
        </div>
      )}
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <div className="card">
          <div className="flex items-center">
            <div className="flex-shrink-0">
              <BarChart3 className="h-8 w-8 text-sui-blue" />
            </div>
            <div className="ml-5 w-0 flex-1">
              <dl>
                <dt className="text-sm font-medium text-gray-500 truncate">
                  Total Tokens Monitored
                </dt>
                <dd className="text-lg font-medium text-gray-900">
                  {stats.totalTokens.toLocaleString()}
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div className="card">
          <div className="flex items-center">
            <div className="flex-shrink-0">
              <AlertTriangle className="h-8 w-8 text-danger" />
            </div>
            <div className="ml-5 w-0 flex-1">
              <dl>
                <dt className="text-sm font-medium text-gray-500 truncate">
                  Flagged Tokens
                </dt>
                <dd className="text-lg font-medium text-gray-900">
                  {stats.flaggedTokens}
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div className="card">
          <div className="flex items-center">
            <div className="flex-shrink-0">
              <TrendingUp className="h-8 w-8 text-warning" />
            </div>
            <div className="ml-5 w-0 flex-1">
              <dl>
                <dt className="text-sm font-medium text-gray-500 truncate">
                  Community Reports
                </dt>
                <dd className="text-lg font-medium text-gray-900">
                  {stats.communityReports}
                </dd>
              </dl>
            </div>
          </div>
        </div>

        <div className="card">
          <div className="flex items-center">
            <div className="flex-shrink-0">
              <Users className="h-8 w-8 text-safe" />
            </div>
            <div className="ml-5 w-0 flex-1">
              <dl>
                <dt className="text-sm font-medium text-gray-500 truncate">
                  Verified Users
                </dt>
                <dd className="text-lg font-medium text-gray-900">
                  {stats.verifiedUsers}
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>

      {/* Token Risk Analysis */}
      <div className="card">
        <div className="flex items-center justify-between mb-6">
          <h3 className="text-lg font-medium text-gray-900">
            Recent Token Risk Analysis
          </h3>
          
          <div className="flex items-center space-x-4">
            {/* Search */}
            <div className="relative">
              <Search className="h-4 w-4 text-gray-400 absolute left-3 top-1/2 transform -translate-y-1/2" />
              <input
                type="text"
                placeholder="Search tokens..."
                className="pl-10 pr-4 py-2 border border-gray-300 rounded-lg text-sm focus:ring-sui-blue focus:border-sui-blue"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
            </div>
            
            {/* Filter */}
            <select
              className="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-sui-blue focus:border-sui-blue"
              value={selectedFilter}
              onChange={(e) => setSelectedFilter(e.target.value as 'all' | 'safe' | 'suspicious' | 'scam')}
            >
              <option value="all">All Status</option>
              <option value="safe">Safe</option>
              <option value="suspicious">Suspicious</option>
              <option value="scam">Scam</option>
            </select>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Token
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Status & Risk Score
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Community Reports
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Last Updated
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Actions
                </th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {filteredTokens.map((token: any) => (
                <tr key={token.id} className="hover:bg-gray-50">
                  <td className="px-6 py-4 whitespace-nowrap">
                    <div>
                      <div className="text-sm font-medium text-gray-900">
                        {token.name}
                      </div>
                      <div className="text-sm text-gray-500">
                        {token.symbol} • {token.id.slice(0, 10)}...
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    {getStatusBadge(token.status, token.riskScore)}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {token.reports} reports
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                    {token.lastUpdated}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                    <button className="text-sui-blue hover:text-blue-800">
                      View Details
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        
        {filteredTokens.length === 0 && (
          <div className="text-center py-8">
            <p className="text-gray-500">No tokens match your search criteria.</p>
          </div>
        )}
      </div>
    </div>
  )
}

export default Dashboard