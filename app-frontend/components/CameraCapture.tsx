'use client'

import { useState, useRef, useEffect } from 'react'

interface CameraCaptureProps {
  onUploadSuccess: (product: any) => void
}

export default function CameraCapture({ onUploadSuccess }: CameraCaptureProps) {
  const videoRef = useRef<HTMLVideoElement>(null)
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const fileInputRef = useRef<HTMLInputElement>(null)

  const [stream, setStream] = useState<MediaStream | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [status, setStatus] = useState<{ type: string; message: string } | null>(null)
  const [cameraStarted, setCameraStarted] = useState(false)
  const [uploadProgress, setUploadProgress] = useState(0)

  useEffect(() => {
    startCamera()
  }, [])

  const startCamera = async () => {
    try {
      const mediaStream = await navigator.mediaDevices.getUserMedia({
        video: {
          width: { ideal: 1280 },
          height: { ideal: 720 },
          facingMode: 'environment'
        }
      })

      if (videoRef.current) {
        videoRef.current.srcObject = mediaStream
        setStream(mediaStream)
        setCameraStarted(true)
        setStatus({ type: 'success', message: 'Camera ready!' })
        setTimeout(() => setStatus(null), 2000)
      }
    } catch (error: any) {
      setStatus({ type: 'error', message: `Camera access denied. Please enable camera permissions.` })
    }
  }

  const stopCamera = () => {
    if (stream) {
      stream.getTracks().forEach(track => track.stop())
      setStream(null)
      if (videoRef.current) {
        videoRef.current.srcObject = null
      }
      setCameraStarted(false)
    }
  }

  const capturePhoto = () => {
    if (!videoRef.current || !canvasRef.current) return

    const video = videoRef.current
    const canvas = canvasRef.current
    const ctx = canvas.getContext('2d')

    if (!ctx) return

    canvas.width = video.videoWidth
    canvas.height = video.videoHeight
    ctx.drawImage(video, 0, 0)

    canvas.toBlob((blob) => {
      if (blob) {
        uploadImage(blob)
      }
    }, 'image/jpeg', 0.9)
  }

  const handleFileSelect = (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0]
    if (file) {
      uploadImage(file)
    }
  }

  const uploadImage = async (imageBlob: Blob | File) => {
    setIsLoading(true)
    setUploadProgress(10)
    setStatus({ type: 'info', message: 'Uploading image...' })

    const formData = new FormData()
    formData.append('image', imageBlob, 'captured-image.jpg')

    try {
      setUploadProgress(30)
      const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001'

      const response = await fetch(`${apiUrl}/upload`, {
        method: 'POST',
        body: formData
      })

      setUploadProgress(60)

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}))
        throw new Error(errorData.error || `Upload failed with status ${response.status}`)
      }

      const data = await response.json()
      setUploadProgress(90)

      // Handle the correct API response format
      if (!data.success || !data.product) {
        throw new Error('Invalid response from server')
      }

      const product = data.product

      setUploadProgress(100)
      setStatus({ type: 'success', message: '✅ Upload successful! AI is analyzing your image...' })
      
      // Pass the product to parent
      onUploadSuccess(product)

      // Clear status after a moment
      setTimeout(() => {
        setStatus(null)
        setUploadProgress(0)
      }, 3000)

    } catch (error: any) {
      console.error('Upload error:', error)
      setStatus({ 
        type: 'error', 
        message: `Upload failed: ${error.message}. Make sure the backend API is running on port 3001.` 
      })
      setUploadProgress(0)
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="card">
      <div className="camera-container" style={{ position: 'relative' }}>
        <video
          ref={videoRef}
          autoPlay
          playsInline
          muted
          style={{
            display: stream ? 'block' : 'none',
            width: '100%',
            height: 'auto',
            maxHeight: '60vh',
            objectFit: 'cover',
            borderRadius: '12px'
          }}
        />
        <canvas ref={canvasRef} style={{ display: 'none' }} />

        {!stream && !cameraStarted && (
          <div style={{
            width: '100%',
            height: '60vh',
            minHeight: '300px',
            background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
            borderRadius: '12px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'white',
            fontSize: '18px',
            flexDirection: 'column',
            gap: '15px'
          }}>
            <div style={{ fontSize: '64px', animation: 'pulse 2s infinite' }}>📸</div>
            <div>Starting camera...</div>
          </div>
        )}

        {isLoading && uploadProgress > 0 && (
          <div style={{
            position: 'absolute',
            bottom: '20px',
            left: '20px',
            right: '20px',
            background: 'rgba(0,0,0,0.7)',
            borderRadius: '8px',
            padding: '10px',
            color: 'white'
          }}>
            <div style={{ marginBottom: '5px', fontSize: '14px' }}>
              Uploading... {uploadProgress}%
            </div>
            <div style={{
              width: '100%',
              height: '6px',
              background: 'rgba(255,255,255,0.2)',
              borderRadius: '3px',
              overflow: 'hidden'
            }}>
              <div style={{
                width: `${uploadProgress}%`,
                height: '100%',
                background: 'linear-gradient(90deg, #4CAF50, #8BC34A)',
                transition: 'width 0.3s ease'
              }} />
            </div>
          </div>
        )}
      </div>

      <div className="controls" style={{ display: 'flex', gap: '12px', justifyContent: 'center', flexWrap: 'wrap' }}>
        <button
          className="btn btn-primary"
          onClick={capturePhoto}
          disabled={!stream || isLoading}
          style={{ 
            fontSize: '18px', 
            padding: '15px 30px',
            opacity: (!stream || isLoading) ? 0.5 : 1,
            cursor: (!stream || isLoading) ? 'not-allowed' : 'pointer'
          }}
        >
          {isLoading ? '⏳ Uploading...' : '📷 Capture & Upload'}
        </button>
        {stream && (
          <button
            className="btn btn-ghost"
            onClick={stopCamera}
            disabled={isLoading}
            style={{ opacity: isLoading ? 0.5 : 1 }}
          >
            ⏹️ Stop Camera
          </button>
        )}
        {!stream && cameraStarted && (
          <button
            className="btn btn-ghost"
            onClick={startCamera}
            disabled={isLoading}
          >
            🔄 Restart Camera
          </button>
        )}
      </div>

      <div className="upload-section" style={{ marginTop: '20px', textAlign: 'center' }}>
        <h3 style={{ marginBottom: '15px', color: 'var(--muted)' }}>Or Upload from Device</h3>
        <label 
          htmlFor="file-upload" 
          className="btn btn-ghost"
          style={{ 
            cursor: isLoading ? 'not-allowed' : 'pointer',
            opacity: isLoading ? 0.5 : 1,
            display: 'inline-block'
          }}
        >
          📁 Choose File
        </label>
        <input
          id="file-upload"
          ref={fileInputRef}
          type="file"
          accept="image/*"
          onChange={handleFileSelect}
          disabled={isLoading}
          style={{ display: 'none' }}
        />
      </div>

      {status && (
        <div className={`status status-${status.type}`} style={{
          marginTop: '20px',
          padding: '15px',
          borderRadius: '8px',
          textAlign: 'center',
          animation: 'slideIn 0.3s ease'
        }}>
          {status.message}
        </div>
      )}
    </div>
  )
}
