import React from 'react';
import { ThemeProvider, createTheme } from '@mui/material/styles';
import CssBaseline from '@mui/material/CssBaseline';
import { Box } from '@mui/material';
import Navbar from './components/Navbar';
import WorkstationArea from './components/WorkstationArea';

const API_BASE = process.env.REACT_APP_API_URL || 'http://localhost:5000';

const darkTheme = createTheme({
  palette: {
    mode: 'dark',
    primary: {
      main: '#90caf9',
    },
    secondary: {
      main: '#f48fb1',
    },
    background: {
      default: '#121212',
      paper: '#1e1e1e',
    },
  },
});

function App() {
  const [activeTab, setActiveTab] = React.useState('Attacks');
  const [siemUrl, setSiemUrl] = React.useState('');

  React.useEffect(() => {
    let cancelled = false;
    const load = async () => {
      try {
        const res = await fetch(`${API_BASE}/api/siem-url`);
        const data = await res.json();
        if (!cancelled && data.url) {
          setSiemUrl(data.url);
        }
      } catch {
        /* backend may be down; SIEM tab will show a hint */
      }
    };
    load();
    return () => {
      cancelled = true;
    };
  }, []);

  return (
    <ThemeProvider theme={darkTheme}>
      <CssBaseline />
      <Box sx={{ display: 'flex', minHeight: '100vh' }}>
        <Navbar activeTab={activeTab} setActiveTab={setActiveTab} />
        <Box
          component="main"
          sx={{
            flexGrow: 1,
            p: 3,
            width: { sm: `calc(100% - 240px)` },
            ml: { sm: '240px' },
          }}
        >
          <WorkstationArea activeTab={activeTab} siemUrl={siemUrl} />
        </Box>
      </Box>
    </ThemeProvider>
  );
}

export default App;
