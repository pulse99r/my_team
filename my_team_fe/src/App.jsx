import { useState } from 'react'
import './App.css'
import Menu from './components/Menu'
import Header from './components/Header'

function App() {
  const [count, setCount] = useState(0)

  return (
    <>
      <div className='app'>
        <Header />
        <Menu />
      </div>
    </>
  )
}

export default App
