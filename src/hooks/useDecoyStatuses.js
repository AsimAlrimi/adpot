import { useState, useEffect } from 'react';
import axios from 'axios';

function useDecoyStatuses() {
  const [decoyStatuses, setDecoyStatuses] = useState({});
  const [userStatuses, setUserStatuses] = useState({});

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (decoyName, userName=null) => {
    try {

      if (decoyName == 'all' || !userName) {
        const response = await axios.get(`http://localhost:5000/api/decoy-status?decoy=${decoyName}`);

        setDecoyStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [decoyName, decoyData] of Object.entries(updatedData)) {
            mergedStatuses[decoyName] = {
              ...prevStatuses[decoyName],
              ...decoyData,
            };
          }
          return mergedStatuses;
        });
      }

      if (userName) {
        const response = await axios.get(`http://localhost:5000/api/decoy-user-status?decoy=${decoyName}&user=${userName}`);
        setUserStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [decoyName, decoyData] of Object.entries(updatedData)) {
            mergedStatuses[decoyName] = {
              ...prevStatuses[decoyName],
              ...decoyData,
            };
          }
          return mergedStatuses;
        });
      }


        
    } catch (err) {
      setError('Failed to fetch decoy statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all', 'all');
  }, []);

  const updateStatus = async (decoyName, enabled, userName = null) => {
    setLoading(true);
    try {
      console.log(enabled)
      const endpoint = enabled ? '/api/enable-decoys' : '/api/disable-decoys';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        decoy: decoyName,
        users: userName ? userName : []
      });
      

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(decoyName, userName);

      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${decoyName}${userName ? ` for user ${userName}` : ''}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    decoyStatuses,
    userStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useDecoyStatuses; 