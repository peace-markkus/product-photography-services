# Product Photography Services

This project implements a blockchain-based platform for managing product photography workflows from shoot coordination through final delivery. Built with Clarity smart contracts, it handles project creation, image tracking, editing status, client approvals, and catalog finalization.

The contract uses efficient map structures to store project metadata and individual image states, allowing studios to coordinate shoots, track editing progress, and manage client approvals transparently. Each project maintains shoot dates, delivery timelines, and payment amounts while individual images can be marked as edited and approved independently.

Core functionality includes project initialization with customizable image counts, secure image upload tracking with hash storage, editing workflow management, client approval mechanisms, and final catalog delivery with IPFS hash support. All operations implement proper authorization checks to ensure only studios and clients can perform their respective actions.
