'use client'

import { useState } from 'react'

interface Product {
  id: string
  image_url: string
  thumbnail_url?: string
  status: string
  created_at: string
  updated_at: string
  title?: string
  description?: string
  brand?: string
  category?: string
  condition?: string
  our_price?: number
  pricing_guidance?: any
  vision_labels?: any[]
  vision_provider?: string
  error?: string
}

interface ProductListProps {
  products: Product[]
  onRefresh: () => void
  isLoading?: boolean
}

export default function ProductList({ products, onRefresh, isLoading }: ProductListProps) {
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null)

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'uploaded': return 'status-info'
      case 'analyzing': return 'status-warning'
      case 'ready': return 'status-success'
      case 'listed': return 'status-success'
      case 'sold': return 'status-success'
      default: return 'status-info'
    }
  }

  const getStatusIcon = (status: string) => {
    switch (status) {
      case 'uploaded': return '📤'
      case 'analyzing': return '🔍'
      case 'ready': return '✅'
      case 'listed': return '📋'
      case 'sold': return '💰'
      default: return '❓'
    }
  }

  const formatDate = (dateString: string) => {
    const date = new Date(dateString)
    const now = new Date()
    const diffMs = now.getTime() - date.getTime()
    const diffMins = Math.floor(diffMs / 60000)
    
    if (diffMins < 1) return 'Just now'
    if (diffMins < 60) return `${diffMins}m ago`
    if (diffMins < 1440) return `${Math.floor(diffMins / 60)}h ago`
    
    return date.toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    })
  }

  if (isLoading) {
    return (
      <div className="card" style={{ textAlign: 'center', padding: '60px 40px' }}>
        <div style={{ 
          fontSize: '48px', 
          marginBottom: '20px',
          animation: 'pulse 2s infinite'
        }}>⏳</div>
        <h3 style={{ marginBottom: '10px' }}>Loading your items...</h3>
        <p style={{ color: 'var(--muted)' }}>
          Please wait while we fetch your inventory
        </p>
      </div>
    )
  }

  if (products.length === 0) {
    return (
      <div className="card" style={{ textAlign: 'center', padding: '60px 40px' }}>
        <div style={{ 
          fontSize: '64px', 
          marginBottom: '20px',
          opacity: 0.5
        }}>📦</div>
        <h3 style={{ marginBottom: '10px', fontSize: '24px' }}>No items yet</h3>
        <p style={{ color: 'var(--muted)', marginBottom: '24px', fontSize: '16px' }}>
          Start by capturing your first item using the camera!
        </p>
        <button className="btn btn-primary" onClick={onRefresh}>
          🔄 Refresh
        </button>
      </div>
    )
  }

  return (
    <div>
      <div style={{ 
        display: 'flex', 
        justifyContent: 'space-between', 
        alignItems: 'center', 
        marginBottom: '24px',
        padding: '0 4px'
      }}>
        <div>
          <h3 style={{ margin: 0, fontSize: '20px' }}>Your Items</h3>
          <p style={{ margin: '4px 0 0 0', fontSize: '14px', color: 'var(--muted)' }}>
            {products.length} item{products.length !== 1 ? 's' : ''} total
          </p>
        </div>
        <button className="btn btn-ghost" onClick={onRefresh}>
          🔄 Refresh
        </button>
      </div>

      <div className="grid" style={{ gap: '16px' }}>
        {products.map((product) => (
          <div 
            key={product.id} 
            className="card" 
            style={{ 
              cursor: 'pointer',
              transition: 'all 0.2s ease',
              ':hover': {
                transform: 'translateY(-2px)',
                boxShadow: '0 8px 24px rgba(0,0,0,0.1)'
              }
            }} 
            onClick={() => setSelectedProduct(product)}
          >
            <div style={{ display: 'flex', gap: '16px', alignItems: 'flex-start' }}>
              <div style={{ flex: '0 0 100px' }}>
                {product.thumbnail_url || product.image_url ? (
                  <div style={{ position: 'relative' }}>
                    <img
                      src={product.thumbnail_url || product.image_url}
                      alt="Product thumbnail"
                      style={{
                        width: '100px',
                        height: '100px',
                        objectFit: 'cover',
                        borderRadius: '8px',
                        background: '#f0f0f0'
                      }}
                      onError={(e) => {
                        e.currentTarget.style.display = 'none'
                        const parent = e.currentTarget.parentElement
                        if (parent) {
                          const placeholder = parent.querySelector('.placeholder-icon') as HTMLElement
                          if (placeholder) placeholder.style.display = 'flex'
                        }
                      }}
                    />
                    <div 
                      className="placeholder-icon"
                      style={{
                        display: 'none',
                        position: 'absolute',
                        top: 0,
                        left: 0,
                        width: '100px',
                        height: '100px',
                        background: 'linear-gradient(135deg, #f0f0f0, #e0e0e0)',
                        borderRadius: '8px',
                        alignItems: 'center',
                        justifyContent: 'center',
                        fontSize: '32px'
                      }}
                    >
                      📷
                    </div>
                  </div>
                ) : (
                  <div style={{
                    width: '100px',
                    height: '100px',
                    background: 'linear-gradient(135deg, #f0f0f0, #e0e0e0)',
                    borderRadius: '8px',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    fontSize: '32px'
                  }}>
                    📷
                  </div>
                )}
              </div>

              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ 
                  display: 'flex', 
                  justifyContent: 'space-between', 
                  alignItems: 'flex-start', 
                  marginBottom: '8px',
                  gap: '8px'
                }}>
                  <h4 style={{ 
                    margin: 0, 
                    fontSize: '16px', 
                    fontWeight: 600,
                    overflow: 'hidden', 
                    textOverflow: 'ellipsis', 
                    whiteSpace: 'nowrap',
                    flex: 1
                  }}>
                    {product.title || `Item #${product.id.slice(-8)}`}
                  </h4>
                  <span 
                    className={`status ${getStatusColor(product.status)}`} 
                    style={{ 
                      fontSize: '11px', 
                      padding: '4px 8px',
                      whiteSpace: 'nowrap',
                      flexShrink: 0
                    }}
                  >
                    {getStatusIcon(product.status)} {product.status}
                  </span>
                </div>

                {product.status === 'analyzing' ? (
                  <div style={{
                    color: 'var(--warning)',
                    fontSize: '13px',
                    margin: '4px 0',
                    lineHeight: '1.4',
                    fontStyle: 'italic',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '6px'
                  }}>
                    <span style={{ animation: 'pulse 2s infinite' }}>🔍</span>
                    AI is analyzing this image...
                  </div>
                ) : product.error ? (
                  <p style={{ 
                    color: 'var(--error)', 
                    fontSize: '13px', 
                    margin: '4px 0', 
                    lineHeight: '1.4' 
                  }}>
                    ⚠️ {product.error}
                  </p>
                ) : product.description ? (
                  <p style={{ 
                    color: 'var(--muted)', 
                    fontSize: '13px', 
                    margin: '4px 0', 
                    lineHeight: '1.4',
                    display: '-webkit-box',
                    WebkitLineClamp: 2,
                    WebkitBoxOrient: 'vertical',
                    overflow: 'hidden'
                  }}>
                    {product.description}
                  </p>
                ) : (
                  <p style={{ 
                    color: 'var(--muted)', 
                    fontSize: '13px', 
                    margin: '4px 0', 
                    lineHeight: '1.4', 
                    fontStyle: 'italic' 
                  }}>
                    No description available
                  </p>
                )}

                <div style={{ display: 'flex', gap: '6px', margin: '8px 0', flexWrap: 'wrap' }}>
                  {product.category && (
                    <span style={{
                      background: 'var(--lift-orange)',
                      color: 'white',
                      padding: '3px 8px',
                      borderRadius: '4px',
                      fontSize: '11px',
                      fontWeight: 600,
                      textTransform: 'capitalize'
                    }}>
                      {product.category}
                    </span>
                  )}
                  {product.condition && (
                    <span style={{
                      background: '#e3f2fd',
                      color: '#1565c0',
                      padding: '3px 8px',
                      borderRadius: '4px',
                      fontSize: '11px',
                      fontWeight: 600,
                      textTransform: 'capitalize'
                    }}>
                      {product.condition.replace('_', ' ')}
                    </span>
                  )}
                  {product.our_price && (
                    <span style={{
                      background: '#e8f5e8',
                      color: '#2e7d32',
                      padding: '3px 8px',
                      borderRadius: '4px',
                      fontSize: '11px',
                      fontWeight: 700
                    }}>
                      ${product.our_price}
                    </span>
                  )}
                </div>

                <p style={{ 
                  color: 'var(--muted)', 
                  fontSize: '12px', 
                  margin: '4px 0',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px'
                }}>
                  <span>🕐 {formatDate(product.created_at)}</span>
                  {product.vision_provider && (
                    <span style={{ opacity: 0.7 }}>• AI: {product.vision_provider}</span>
                  )}
                </p>
              </div>
            </div>
          </div>
        ))}
      </div>

      {selectedProduct && (
        <ProductDetailModal 
          product={selectedProduct} 
          onClose={() => setSelectedProduct(null)} 
        />
      )}

      <style jsx>{`
        @keyframes pulse {
          0%, 100% {
            opacity: 1;
            transform: scale(1);
          }
          50% {
            opacity: 0.6;
            transform: scale(0.98);
          }
        }
      `}</style>
    </div>
  )
}

interface ProductDetailModalProps {
  product: Product
  onClose: () => void
}

function ProductDetailModal({ product, onClose }: ProductDetailModalProps) {
  return (
    <div 
      style={{
        position: 'fixed',
        top: 0,
        left: 0,
        right: 0,
        bottom: 0,
        background: 'rgba(0, 0, 0, 0.6)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 1000,
        padding: '20px',
        backdropFilter: 'blur(4px)',
        animation: 'fadeIn 0.2s ease'
      }} 
      onClick={onClose}
    >
      <div 
        className="card" 
        style={{ 
          maxWidth: '600px', 
          width: '100%',
          maxHeight: '90vh',
          overflow: 'auto',
          animation: 'slideUp 0.3s ease'
        }} 
        onClick={(e) => e.stopPropagation()}
      >
        <div style={{ 
          display: 'flex', 
          justifyContent: 'space-between', 
          alignItems: 'center', 
          marginBottom: '20px',
          paddingBottom: '16px',
          borderBottom: '1px solid rgba(0,0,0,0.05)'
        }}>
          <h3 style={{ margin: 0 }}>Item Details</h3>
          <button 
            className="btn btn-ghost" 
            onClick={onClose}
            style={{ 
              padding: '8px 12px',
              minWidth: 'auto',
              fontSize: '18px'
            }}
          >
            ✕
          </button>
        </div>

        <div style={{ textAlign: 'center', marginBottom: '24px' }}>
          <img
            src={product.thumbnail_url || product.image_url}
            alt="Product"
            style={{
              maxWidth: '100%',
              maxHeight: '400px',
              borderRadius: '12px',
              objectFit: 'contain',
              boxShadow: '0 4px 12px rgba(0,0,0,0.1)'
            }}
            onError={(e) => {
              e.currentTarget.src = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMTAwJSIgaGVpZ2h0PSIxMDAlIiBmaWxsPSIjZjBmMGYwIi8+PHRleHQgeD0iNTAlIiB5PSI1MCUiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSIxNCIgZmlsbD0iIzk5OSIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZHk9Ii4zZW0iPk5vIEltYWdlPC90ZXh0Pjwvc3ZnPg=='
            }}
          />
        </div>

        {product.title && (
          <div style={{ marginBottom: '16px' }}>
            <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Title</strong>
            <p style={{ margin: '4px 0 0 0', fontSize: '16px' }}>{product.title}</p>
          </div>
        )}

        {product.description && (
          <div style={{ marginBottom: '16px' }}>
            <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Description</strong>
            <p style={{ margin: '4px 0 0 0', fontSize: '14px', lineHeight: '1.6' }}>{product.description}</p>
          </div>
        )}

        <div style={{ 
          display: 'grid', 
          gridTemplateColumns: '1fr 1fr', 
          gap: '16px', 
          marginBottom: '16px' 
        }}>
          {product.brand && (
            <div>
              <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Brand</strong>
              <p style={{ margin: '4px 0 0 0' }}>{product.brand}</p>
            </div>
          )}
          {product.category && (
            <div>
              <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Category</strong>
              <p style={{ margin: '4px 0 0 0', textTransform: 'capitalize' }}>{product.category}</p>
            </div>
          )}
          {product.condition && (
            <div>
              <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Condition</strong>
              <p style={{ margin: '4px 0 0 0', textTransform: 'capitalize' }}>
                {product.condition.replace('_', ' ')}
              </p>
            </div>
          )}
          <div>
            <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>Status</strong>
            <p style={{ margin: '4px 0 0 0' }}>
              <span className={`status ${getStatusColor(product.status)}`} style={{ fontSize: '12px', padding: '4px 8px' }}>
                {getStatusIcon(product.status)} {product.status}
              </span>
            </p>
          </div>
        </div>

        {product.our_price && (
          <div style={{ 
            marginBottom: '16px', 
            padding: '16px', 
            background: 'linear-gradient(135deg, #e8f5e8, #f1f8f1)', 
            borderRadius: '8px',
            border: '1px solid #c8e6c9'
          }}>
            <strong style={{ fontSize: '14px', color: '#2e7d32' }}>Suggested Price</strong>
            <p style={{ 
              margin: '4px 0 0 0', 
              fontSize: '24px', 
              fontWeight: 700, 
              color: '#2e7d32' 
            }}>
              ${product.our_price}
            </p>
          </div>
        )}

        {product.vision_labels && product.vision_labels.length > 0 && (
          <div style={{ marginBottom: '16px' }}>
            <strong style={{ fontSize: '14px', color: 'var(--muted)' }}>AI Vision Labels</strong>
            <div style={{ marginTop: '8px', display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
              {product.vision_labels.slice(0, 10).map((label: any, index: number) => (
                <span key={index} style={{
                  background: '#e3f2fd',
                  color: '#1565c0',
                  padding: '4px 10px',
                  borderRadius: '4px',
                  fontSize: '12px',
                  fontWeight: 500
                }}>
                  {label.label} ({Math.round(label.confidence * 100)}%)
                </span>
              ))}
            </div>
          </div>
        )}

        <div style={{ 
          display: 'flex', 
          gap: '12px', 
          justifyContent: 'center',
          paddingTop: '16px',
          borderTop: '1px solid rgba(0,0,0,0.05)'
        }}>
          {product.image_url && (
            <a
              href={product.image_url}
              target="_blank"
              rel="noopener noreferrer"
              className="btn btn-primary"
            >
              🔗 View Original
            </a>
          )}
          <button className="btn btn-ghost" onClick={onClose}>
            Close
          </button>
        </div>
      </div>

      <style jsx>{`
        @keyframes fadeIn {
          from { opacity: 0; }
          to { opacity: 1; }
        }
        @keyframes slideUp {
          from {
            opacity: 0;
            transform: translateY(20px);
          }
          to {
            opacity: 1;
            transform: translateY(0);
          }
        }
      `}</style>
    </div>
  )

  function getStatusColor(status: string) {
    switch (status) {
      case 'uploaded': return 'status-info'
      case 'analyzing': return 'status-warning'
      case 'ready': return 'status-success'
      case 'listed': return 'status-success'
      case 'sold': return 'status-success'
      default: return 'status-info'
    }
  }

  function getStatusIcon(status: string) {
    switch (status) {
      case 'uploaded': return '📤'
      case 'analyzing': return '🔍'
      case 'ready': return '✅'
      case 'listed': return '📋'
      case 'sold': return '💰'
      default: return '❓'
    }
  }
}
