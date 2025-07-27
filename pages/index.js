import React from "react";
import Navbar from "../components/Navbar";
import Hero from "../components/Hero";
import Features from "../components/Features";
import PropertiesGrid from "../components/PropertiesGrid";
import Team from "../components/Team";
import Footer from "../components/Footer";

const HomePage = () => (
  <div className="max-w-7xl mx-auto px-4">
    <Navbar />
    <Hero />
    <Features />
    <PropertiesGrid />
    <Team />
    <Footer />
  </div>
);

export default HomePage;
