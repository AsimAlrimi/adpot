import React, { useState } from 'react';
import {
  Box, List, ListItem, ListItemButton, ListItemIcon, ListItemText,
  BottomNavigation, BottomNavigationAction, Drawer, IconButton,
  AppBar, Toolbar, Typography, useMediaQuery, useTheme, Paper
} from '@mui/material';
import { Menu as MenuIcon } from '@mui/icons-material';
import {
  Security as SecurityIcon,
  BugReport as BugReportIcon,
  Warning as WarningIcon,
  Token as TokenIcon,
  Search as SearchIcon,
  Settings as SettingsIcon,
  Monitor as MonitorIcon
} from '@mui/icons-material';

const tabs = [
  { name: 'Attacks', icon: <SecurityIcon /> },
  { name: 'Decoys', icon: <BugReportIcon /> },
  { name: 'CVE', icon: <WarningIcon /> },
  { name: 'Enumeration', icon: <SearchIcon /> },
  { name: 'Old Protocols', icon: <SettingsIcon /> },
  { name: 'Honeytokens', icon: <TokenIcon /> },
  { name: 'SIEM', icon: <MonitorIcon /> },
];

// Shared sidebar list used in both desktop and mobile drawer
function SidebarList({ activeTab, setActiveTab, onSelect }) {
  return (
    <List>
      {tabs.map((tab) => (
        <ListItem key={tab.name} disablePadding>
          <ListItemButton
            selected={activeTab === tab.name}
            onClick={() => {
              setActiveTab(tab.name);
              onSelect?.();
            }}
            sx={{
              '&.Mui-selected': {
                backgroundColor: 'rgba(144, 202, 249, 0.08)',
                '&:hover': { backgroundColor: 'rgba(144, 202, 249, 0.12)' },
              },
            }}
          >
            <ListItemIcon sx={{ color: activeTab === tab.name ? 'primary.main' : 'inherit' }}>
              {tab.icon}
            </ListItemIcon>
            <ListItemText primary={tab.name} />
          </ListItemButton>
        </ListItem>
      ))}
    </List>
  );
}

function Navbar({ activeTab, setActiveTab }) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const [drawerOpen, setDrawerOpen] = useState(false);

  // Bottom nav only shows first 5 tabs; rest go in drawer
  const bottomTabs = tabs.slice(0, 5);

  if (isMobile) {
    return (
      <>
        {/* Top AppBar with hamburger for all tabs */}
        <AppBar position="fixed" color="default" elevation={1}>
          <Toolbar variant="dense">
            <IconButton edge="start" onClick={() => setDrawerOpen(true)} sx={{ mr: 1 }}>
              <MenuIcon />
            </IconButton>
            <Typography variant="h6" noWrap>{activeTab}</Typography>
          </Toolbar>
        </AppBar>

        {/* Drawer for full tab list */}
        <Drawer
          anchor="left"
          open={drawerOpen}
          onClose={() => setDrawerOpen(false)}
        >
          <Box sx={{ width: 240 }} role="presentation">
            <SidebarList
              activeTab={activeTab}
              setActiveTab={setActiveTab}
              onSelect={() => setDrawerOpen(false)}
            />
          </Box>
        </Drawer>


      </>
    );
  }

  // Desktop: original fixed sidebar
  return (
    <Box
      sx={{
        width: 240,
        flexShrink: 0,
        borderRight: '1px solid rgba(255, 255, 255, 0.12)',
        height: '100vh',
        position: 'fixed',
        left: 0,
        top: 0,
      }}
    >
      <SidebarList activeTab={activeTab} setActiveTab={setActiveTab} />
    </Box>
  );
}

export default Navbar;