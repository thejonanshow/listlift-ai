'use client'

import { useState, useRef, useEffect } from 'react'
import { io, Socket } from 'socket.io-client'
import CameraCapture from '@/components/CameraCapture'
import ProductList from '@/components/ProductList'

export default function Home() {
  const [activeTab, setActiveTab] = useState<'capture' | 'inventory'>('capture')
  const [products, setProducts] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [connectionStatus, setConnectionStatus] = useState<'connecting' | 'connected' | 'disconnected'>('connecting')
  const socketRef = useRef<Socket | null>(null)

  // Initialize WebSocket connection
  useEffect(() => {
    const wsUrl = process.env.NEXT_PUBLIC_WS_URL || 'http://localhost:3001'
    
    socketRef.current = io(wsUrl, {
      reconnection: true,
      reconnectionDelay: 1000,
      reconnectionAttempts: 5
    })

    const socket = socketRef.current

    socket.on('connect', () => {
      console.log('✅ WebSocket connected')
      setConnectionStatus('connected')
    })

    socket.on('disconnect', () => {
      console.log('❌ WebSocket disconnected')
      setConnectionStatus('disconnected')
    })

    socket.on('connect_error', (error) => {
      console.error('WebSocket connection error:', error)
      setConnectionStatus('disconnected')
    })

    // Listen for real-time product updates
    socket.on('product:created', (product) => {
      console.log('New product created:', product)
      setProducts(prev => [product, ...prev])
    })

    socket.on('product:analyzing', ({ productId }) => {
      console.log('Product analyzing:', productId)
      setProducts(prev => prev.map(p => 
        p.id === productId ? { ...p, status: 'analyzing' } : p
      ))
    })

    socket.on('product:vision_complete', ({ productId, visionResult }) => {
      console.log('Vision analysis complete:', productId)
      setProducts(prev => prev.map(p => 
        p.id === productId 
          ? { ...p, vision_labels: visionResult.labels, vision_provider: visionResult.provider }
          : p
      ))
    })

    socket.on('product:ready', (product) => {
      console.log('Product ready:', product)
      setProducts(prev => prev.map(p => 
        p.id === product.id ? product : p
      ))
    })

    socket.on('product:updated', (product) => {
      console.log('Product updated:', product)
      setProducts(prev => prev.map(p => 
        p.id === product.id ? product : p
      ))
    })

    socket.on('product:deleted', ({ id }) => {
      console.log('Product deleted:', id)
      setProducts(prev => prev.filter(p => p.id !== id))
    })

    socket.on('product:error', ({ productId, error }) => {
      console.error('Product error:', productId, error)
      setProducts(prev => prev.map(p => 
        p.id === productId ? { ...p, status: 'uploaded', error } : p
      ))
    })

    return () => {
      socket.disconnect()
    }
  }, [])

  // Fetch initial products
  const refreshProducts = async () => {
    setIsLoading(true)
    try {
      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001'
      const response = await fetch(`${apiUrl}/products`)
      if (response.ok) {
        const data = await response.json()
        setProducts(data.products || [])
      } else {
        console.error('Failed to fetch products:', response.status)
      }
    } catch (error) {
      console.error('Failed to fetch products:', error)
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => {
    refreshProducts()
  }, [])

  const handleUploadSuccess = (product: any) => {
    // Product will be added via WebSocket event, but we can switch tabs immediately
    setActiveTab('inventory')
  }

  return (
    <div className="container">
      <header style={{ 
        display: 'flex', 
        justifyContent: 'space-between', 
        alignItems: 'center',
        padding: '20px 0',
        borderBottom: '1px solid rgba(11, 12, 13, 0.04)'
      }}>
        <a className="brand" href="/" style={{ textDecoration: 'none', display: 'flex', alignItems: 'center', gap: '12px' }}>
          <div className="logo" style={{
            width: '48px',
            height: '48px',
            background: 'linear-gradient(135deg, var(--lift-orange), #ff7f50)',
            borderRadius: '12px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'white',
            fontWeight: 800,
            fontSize: '20px',
            boxShadow: '0 4px 12px rgba(255, 90, 46, 0.3)'
          }}>LL</div>
          <div>
            <div style={{ fontWeight: 800, fontSize: '20px', color: 'var(--text)' }}>ListLift AI</div>
            <div style={{ fontSize: '12px', color: 'var(--muted)', marginTop: '2px' }}>
              {connectionStatus === 'connected' ? '🟢 Connected' : connectionStatus === 'connecting' ? '🟡 Connecting...' : '🔴 Disconnected'}
            </div>
          </div>
        </a>
        <nav style={{ display: 'flex', gap: '8px', alignItems: 'center' }}>
          <button
            className={`btn ${activeTab === 'capture' ? 'btn-primary' : 'btn-ghost'}`}
            onClick={() => setActiveTab('capture')}
            style={{ fontSize: '14px' }}
          >
            📸 Capture
          </button>
          <button
            className={`btn ${activeTab === 'inventory' ? 'btn-primary' : 'btn-ghost'}`}
            onClick={() => setActiveTab('inventory')}
            style={{ fontSize: '14px', position: 'relative' }}
          >
            📦 Inventory
            {products.length > 0 && (
              <span style={{
                position: 'absolute',
                top: '-8px',
                right: '-8px',
                background: 'var(--lift-orange)',
                color: 'white',
                borderRadius: '12px',
                padding: '2px 6px',
                fontSize: '11px',
                fontWeight: 700,
                minWidth: '20px',
                textAlign: 'center'
              }}>
                {products.length}
              </span>
            )}
          </button>
        </nav>
      </header>

      <main style={{ padding: '40px 0' }}>
        {activeTab === 'capture' ? (
          <div>
            <div style={{ textAlign: 'center', marginBottom: '30px' }}>
              <h1 style={{ 
                color: 'var(--lift-orange)', 
                marginBottom: '12px',
                fontSize: '36px',
                fontWeight: 800
              }}>
                📸 Snap & List
              </h1>
              <p style={{ color: 'var(--muted)', fontSize: '18px', lineHeight: '1.6', maxWidth: '600px', margin: '0 auto' }}>
                Take a photo of your item and let AI create the perfect listing with intelligent descriptions and pricing
              </p>
            </div>
            <CameraCapture onUploadSuccess={handleUploadSuccess} />
          </div>
        ) : (
          <div>
            <div style={{ textAlign: 'center', marginBottom: '30px' }}>
              <h1 style={{ 
                color: 'var(--lift-orange)', 
                marginBottom: '12px',
                fontSize: '36px',
                fontWeight: 800
              }}>
                📦 Your Inventory
              </h1>
              <p style={{ color: 'var(--muted)', fontSize: '18px', lineHeight: '1.6', maxWidth: '600px', margin: '0 auto' }}>
                {isLoading ? 'Loading your items...' : 
                 products.length === 0 ? 'No items yet - start capturing!' :
                 `${products.length} item${products.length !== 1 ? 's' : ''} ready to list`}
              </p>
            </div>
            <ProductList 
              products={products} 
              onRefresh={refreshProducts}
              isLoading={isLoading}
            />
          </div>
        )}
      </main>

      <footer style={{
        marginTop: '60px',
        padding: '32px 0',
        borderTop: '1px solid rgba(11, 12, 13, 0.04)',
        textAlign: 'center',
        color: 'var(--muted)',
        fontSize: '14px'
      }}>
        <div style={{ marginBottom: '8px' }}>
          <div style={{ fontWeight: 700, fontSize: '16px', color: 'var(--text)' }}>ListLift AI</div>
        </div>
        <div>Earn from day one • Built for dreamers, builders & givers</div>
        <div style={{ marginTop: '12px', fontSize: '12px' }}>
          Powered by Claude AI • {new Date().getFullYear()}
        </div>
      </footer>

      <style jsx>{`
        @keyframes slideIn {
          from {
            opacity: 0;
            transform: translateY(-10px);
          }
          to {
            opacity: 1;
            transform: translateY(0);
          }
        }

        @keyframes pulse {
          0%, 100% {
            opacity: 1;
            transform: scale(1);
          }
          50% {
            opacity: 0.7;
            transform: scale(0.95);
          }
        }
      `}</style>
    </div>
  )
}
