import React, { useState, useEffect } from 'react'
import { useCurrentAccount, useSuiClient } from '@mysten/dapp-kit'
import { Star, Send, AlertTriangle, CheckCircle, ExternalLink } from 'lucide-react'
import { safeNotifyContract, FeedbackData } from '../contract'

interface FeedbackFormData {
  tokenId: string
  rating: number
  comment: string
  flags: string[]
}

const FLAG_OPTIONS = [
  { value: 'honeypot', label: 'Honeypot Token', description: 'Cannot sell after buying' },
  { value: 'no_liquidity', label: 'No Liquidity', description: 'Very low or fake liquidity' },
  { value: 'fake_team', label: 'Fake Team', description: 'Anonymous or fake team members' },
  { value: 'rug_pull', label: 'Rug Pull', description: 'Signs of exit scam or rug pull' },
  { value: 'suspicious_activity', label: 'Suspicious Activity', description: 'Unusual on-chain behavior' },
]

const FeedbackInterface: React.FC = () => {
  const currentAccount = useCurrentAccount()
  const suiClient = useSuiClient()
  
  const [formData, setFormData] = useState<FeedbackData>({
    tokenId: '',
    rating: 0,
    comment: '',
    flags: [],
  })
  
  const [submitting, setSubmitting] = useState(false)
  const [submitted, setSubmitted] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [contractDeployed, setContractDeployed] = useState(false)

  useEffect(() => {
    setContractDeployed(safeNotifyContract.isDeployed())
  }, [])

  const handleRatingChange = (rating: number) => {
    setFormData(prev => ({ ...prev, rating }))
  }

  const handleFlagToggle = (flagValue: string) => {
    setFormData(prev => ({
      ...prev,
      flags: prev.flags.includes(flagValue)
        ? prev.flags.filter(f => f !== flagValue)
        : [...prev.flags, flagValue]
    }))
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    if (!currentAccount) {
      setError('Please connect your wallet first')
      return
    }

    if (!formData.tokenId || formData.rating === 0) {
      setError('Please fill in all required fields')
      return
    }

    setSubmitting(true)
    setError(null)

    try {
      // Use contract integration for feedback submission
      await safeNotifyContract.simulateSubmitFeedback(formData)
      
      // Reset form and show success
      setFormData({
        tokenId: '',
        rating: 0,
        comment: '',
        flags: [],
      })
      setSubmitted(true)
      
      // Hide success message after 5 seconds
      setTimeout(() => setSubmitted(false), 5000)
      
    } catch (err: any) {
      setError(err.message || 'Failed to submit feedback. Please try again.')
    } finally {
      setSubmitting(false)
    }
  }

  const renderStars = () => {
    return (
      <div className="flex items-center space-x-1">
        {[1, 2, 3, 4, 5].map((star) => (
          <button
            key={star}
            type="button"
            onClick={() => handleRatingChange(star)}
            className={`p-1 rounded transition-colors ${
              star <= formData.rating
                ? 'text-yellow-400 hover:text-yellow-500'
                : 'text-gray-300 hover:text-yellow-300'
            }`}
          >
            <Star className="h-6 w-6 fill-current" />
          </button>
        ))}
        <span className="ml-2 text-sm text-gray-600">
          {formData.rating > 0 ? `${formData.rating}/5` : 'Select rating'}
        </span>
      </div>
    )
  }

  if (submitted) {
    return (
      <div className="card max-w-2xl mx-auto">
        <div className="text-center py-8">
          <CheckCircle className="h-16 w-16 text-green-500 mx-auto mb-4" />
          <h3 className="text-lg font-medium text-gray-900 mb-2">
            Thank you for your feedback!
          </h3>
          <p className="text-gray-600">
            Your report has been submitted and will help other users stay safe.
          </p>
        </div>
      </div>
    )
  }

  return (
    <div className="card max-w-2xl mx-auto">
      {/* Contract Status Indicator */}
      {!contractDeployed && (
        <div className="bg-orange-50 border border-orange-200 rounded-lg p-4 mb-6">
          <div className="flex items-center space-x-2">
            <AlertTriangle className="h-5 w-5 text-orange-600" />
            <div>
              <p className="text-sm font-medium text-orange-800">
                Demo Mode - Simulated Feedback Submission
              </p>
              <p className="text-xs text-orange-600">
                Deploy the smart contract to submit real feedback to the blockchain.
              </p>
            </div>
          </div>
        </div>
      )}
      
      <div className="mb-6">
        <h3 className="text-lg font-medium text-gray-900 mb-2">
          Submit Token Feedback
        </h3>
        <p className="text-gray-600">
          Help the community by reporting your experience with tokens.
          Your feedback contributes to the safety of all users.
        </p>
      </div>

      <form onSubmit={handleSubmit} className="space-y-6">
        {/* Token ID Input */}
        <div>
          <label htmlFor="tokenId" className="block text-sm font-medium text-gray-700 mb-2">
            Token ID or Address *
          </label>
          <input
            type="text"
            id="tokenId"
            required
            className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-sui-blue focus:border-sui-blue"
            placeholder="0x..."
            value={formData.tokenId}
            onChange={(e) => setFormData(prev => ({ ...prev, tokenId: e.target.value }))}
          />
          <p className="text-xs text-gray-500 mt-1">
            Enter the full token ID or contract address
          </p>
        </div>

        {/* Rating */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-2">
            Safety Rating *
          </label>
          {renderStars()}
          <p className="text-xs text-gray-500 mt-1">
            1 = Very Dangerous, 5 = Very Safe
          </p>
        </div>

        {/* Comment */}
        <div>
          <label htmlFor="comment" className="block text-sm font-medium text-gray-700 mb-2">
            Your Experience
          </label>
          <textarea
            id="comment"
            rows={4}
            className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-sui-blue focus:border-sui-blue"
            placeholder="Describe your experience with this token..."
            value={formData.comment}
            onChange={(e) => setFormData(prev => ({ ...prev, comment: e.target.value }))}
          />
        </div>

        {/* Flags */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-3">
            Issue Flags (Select all that apply)
          </label>
          <div className="space-y-3">
            {FLAG_OPTIONS.map((flag) => (
              <div key={flag.value} className="flex items-start">
                <input
                  type="checkbox"
                  id={flag.value}
                  checked={formData.flags.includes(flag.value)}
                  onChange={() => handleFlagToggle(flag.value)}
                  className="mt-1 h-4 w-4 text-sui-blue focus:ring-sui-blue border-gray-300 rounded"
                />
                <div className="ml-3">
                  <label htmlFor={flag.value} className="text-sm font-medium text-gray-700">
                    {flag.label}
                  </label>
                  <p className="text-xs text-gray-500">{flag.description}</p>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Error Message */}
        {error && (
          <div className="flex items-center space-x-2 text-red-600 bg-red-50 p-3 rounded-lg">
            <AlertTriangle className="h-5 w-5 flex-shrink-0" />
            <span className="text-sm">{error}</span>
          </div>
        )}

        {/* Submit Button */}
        <div className="flex justify-end space-x-3">
          <button
            type="button"
            onClick={() => {
              setFormData({
                tokenId: '',
                rating: 0,
                comment: '',
                flags: [],
              })
              setError(null)
            }}
            className="btn-secondary"
          >
            Clear
          </button>
          <button
            type="submit"
            disabled={submitting || !currentAccount}
            className="btn-primary flex items-center space-x-2 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {submitting ? (
              <>
                <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
                <span>Submitting...</span>
              </>
            ) : (
              <>
                <Send className="h-4 w-4" />
                <span>Submit Feedback</span>
              </>
            )}
          </button>
        </div>
      </form>

      <div className="mt-6 p-4 bg-blue-50 rounded-lg">
        <div className="flex items-start space-x-2">
          <AlertTriangle className="h-5 w-5 text-blue-600 flex-shrink-0 mt-0.5" />
          <div className="text-sm text-blue-800">
            <p className="font-medium mb-1">Important Notes:</p>
            <ul className="space-y-1 text-xs">
              <li>• Your feedback is public and helps protect the community</li>
              <li>• False or malicious reports may affect your reputation score</li>
              <li>• Always verify token information before interacting</li>
            </ul>
          </div>
        </div>
      </div>
    </div>
  )
}

export default FeedbackInterface