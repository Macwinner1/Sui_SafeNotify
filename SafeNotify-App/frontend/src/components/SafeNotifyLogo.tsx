import React from 'react'

interface SafeNotifyLogoProps {
  size?: number
  className?: string
  animated?: boolean
}

const SafeNotifyLogo: React.FC<SafeNotifyLogoProps> = ({ 
  size = 40, 
  className = "",
  animated = false 
}) => {
  return (
    <svg 
      width={size} 
      height={size} 
      viewBox="0 0 40 40" 
      fill="none" 
      xmlns="http://www.w3.org/2000/svg"
      className={`${className} ${animated ? 'animate-pulse' : ''}`}
    >
      {/* Outer hexagon (blockchain inspired) */}
      <path 
        d="M20 2L34.641 11V29L20 38L5.359 29V11L20 2Z" 
        fill="url(#gradient1)" 
        stroke="url(#gradient2)" 
        strokeWidth="1.5"
        className={animated ? 'animate-pulse' : ''}
      />
      
      {/* Inner shield */}
      <path 
        d="M20 6L30 12V24C30 24 26 32 20 32C14 32 10 24 10 24V12L20 6Z" 
        fill="url(#gradient3)"
      />
      
      {/* Security checkmark */}
      <path 
        d="M16 19L18.5 21.5L24 16" 
        stroke="white" 
        strokeWidth="2.5" 
        strokeLinecap="round" 
        strokeLinejoin="round"
        className={animated ? 'animate-bounce' : ''}
      />
      
      {/* Blockchain nodes */}
      <circle cx="8" cy="20" r="1.5" fill="#4da6ff" opacity="0.8" className={animated ? 'animate-ping' : ''}/>
      <circle cx="32" cy="20" r="1.5" fill="#4da6ff" opacity="0.8" className={animated ? 'animate-ping' : ''}/>
      <circle cx="20" cy="5" r="1.5" fill="#4da6ff" opacity="0.8" className={animated ? 'animate-ping' : ''}/>
      <circle cx="20" cy="35" r="1.5" fill="#4da6ff" opacity="0.8" className={animated ? 'animate-ping' : ''}/>
      
      {/* Connection lines */}
      <line x1="9.5" y1="20" x2="14" y2="20" stroke="#4da6ff" strokeWidth="1" opacity="0.6"/>
      <line x1="26" y1="20" x2="30.5" y2="20" stroke="#4da6ff" strokeWidth="1" opacity="0.6"/>
      <line x1="20" y1="6.5" x2="20" y2="10" stroke="#4da6ff" strokeWidth="1" opacity="0.6"/>
      <line x1="20" y1="30" x2="20" y2="33.5" stroke="#4da6ff" strokeWidth="1" opacity="0.6"/>
      
      <defs>
        {/* Main gradient */}
        <linearGradient id="gradient1" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" style={{stopColor:'#667eea', stopOpacity:1}} />
          <stop offset="50%" style={{stopColor:'#4da6ff', stopOpacity:1}} />
          <stop offset="100%" style={{stopColor:'#764ba2', stopOpacity:1}} />
        </linearGradient>
        
        {/* Border gradient */}
        <linearGradient id="gradient2" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" style={{stopColor:'#4da6ff', stopOpacity:1}} />
          <stop offset="100%" style={{stopColor:'#667eea', stopOpacity:1}} />
        </linearGradient>
        
        {/* Shield gradient */}
        <linearGradient id="gradient3" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" style={{stopColor:'#10b981', stopOpacity:1}} />
          <stop offset="100%" style={{stopColor:'#059669', stopOpacity:1}} />
        </linearGradient>
      </defs>
    </svg>
  )
}

export default SafeNotifyLogo