import { useState, useEffect } from 'react';
import axios from 'axios';

function useCveStatuses() {
  const [cveStatuses, setCveStatuses] = useState({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (cveName) => {
    try {

      if (true) {
        const response = await axios.get(`http://localhost:5000/api/cve-status?cve=${cveName}`);

        setCveStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [cveName, cveData] of Object.entries(updatedData)) {
            mergedStatuses[cveName] = {
              ...prevStatuses[cveName],
              ...cveData,
            };
          }
          return mergedStatuses;
        });
      }
        
    } catch (err) {
      setError('Failed to fetch cve statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all');
  }, []);

  const updateStatus = async (cveName, enabled) => {
    setLoading(true);
    try {
      const endpoint = enabled ? '/api/enable-cves' : '/api/disable-cves';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        cve: cveName
      });
      

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(cveName);

      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${cveName}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    cveStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useCveStatuses; 