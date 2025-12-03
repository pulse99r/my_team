import React from 'react'
import  './css/menu.css'

const Menu = () => {
  return (
    <ul className="menu">
        <li className="menu-item">home</li>
        <li className="menu-item">friends</li>
        <li className="menu-item">followers</li>
        <li className="menu-item">following</li>
        <li className="menu-item">inbox</li>
        <li className="menu-item">login</li>
        <li className="menu-item">logout</li>
    </ul>
  )
}

export default Menu