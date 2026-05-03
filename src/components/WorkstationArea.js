import React from 'react';
import { Paper, Typography } from '@mui/material';
import AttacksTab from './tabs/AttacksTab';
import DecoysTab from './tabs/DecoysTab';
import CVETab from './tabs/CVETab';
import HoneytokensTab from './tabs/HoneytokensTab';
import EnumerationTab from './tabs/EnumerationTab';
import OldProtocolsTab from './tabs/OldProtocolsTab';

function WorkstationArea({ activeTab, siemUrl }) {
  const renderContent = () => {
    switch (activeTab) {
      case 'Attacks':
        return <AttacksTab />;
      case 'Decoys':
        return <DecoysTab />;
      case 'CVE':
        return <CVETab />;
      case 'Enumeration':
        return <EnumerationTab />;
      case 'Old Protocols':
        return <OldProtocolsTab />;
      case 'Honeytokens':
        return <HoneytokensTab />;
      case 'SIEM':
        if (siemUrl) {
          window.open(siemUrl, '_blank');
          return null;
        }
        return (
          <Typography sx={{ p: 2 }} color="text.secondary">
            Set <code>siem_url</code> in <code>server/config/connection.json</code> or the{' '}
            <code>SIEM_URL</code> environment variable, then restart the Flask server.
          </Typography>
        );

      default:
        return null;
    }
  };

  return (
    <Paper
      sx={{
        p: 2,
        display: 'flex',
        flexDirection: 'column',
        borderRadius: 2,
        minHeight: '80vh',
      }}
    >
      {renderContent()}
    </Paper>
  );
}

export default WorkstationArea; 